import SwiftUI
import LocalAuthentication

struct ContentView: View {
    @StateObject private var viewModel = FichajeViewModel()
    // @State private var pestanaSeleccionada: Int = 0
    @State private var isAuthenticated: Bool = false
    @State private var authErrorMsg: String? = nil

    var body: some View {
        Group {
            if isAuthenticated {
                NavigationView {
                    VStack(spacing: 24) {
                        VStack(spacing: 8) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 80))
                                .foregroundColor(.blue)

                            Text("Bienvenida,")
                                .font(.subheadline)
                                .foregroundColor(.gray)

                            Text(viewModel.nombreUsuario)
                                .font(.title)
                                .fontWeight(.bold)
                        }
                        .padding(.top, 20)

                        Divider()
                            .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Estado Actual")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            HStack {
                                Image(systemName: "clock.fill")
                                    .foregroundColor(.blue)
                                Text("Último registro:")
                                Spacer()
                                Text(viewModel.ultimoTipo ?? "Sin registros hoy")
                                    .fontWeight(.semibold)
                                    .foregroundColor(viewModel.ultimoTipo == "Entrada" ? .green : .orange)
                            }

                            HStack {
                                Image(systemName: "calendar")
                                    .foregroundColor(.blue)
                                Text("Fecha y hora:")
                                Spacer()
                                Text(viewModel.ultimaFechahora ?? "---")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .padding(.horizontal)

                        Spacer()

                        Button(action: {
                            viewModel.realizarFichaje()
                        }) {
                            HStack {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Image(systemName: viewModel.proximoEsEntrada ? "arrow.right.circle.fill" : "arrow.left.circle.fill")
                                    Text(viewModel.proximoEsEntrada ? "Fichar Entrada" : "Fichar Salida")
                                        .fontWeight(.bold)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(viewModel.proximoEsEntrada ? Color.green : Color.red)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        .disabled(viewModel.isLoading)

                        Spacer()
                    }
                    .navigationTitle("Control de Fichajes")
                    .navigationBarTitleDisplayMode(.inline)
                    .alert(isPresented: $viewModel.showAlert) {
                        Alert(
                            title: Text("Aviso"),
                            message: Text(viewModel.mensajeAlerta ?? ""),
                            dismissButton: .default(Text("OK"))
                        )
                    }

                    // ── HISTÓRICO — comentado hasta tener el SP listo ──────────
                    // Picker("Selecciona una opción", selection: $pestanaSeleccionada) {
                    //     Text("Fichar").tag(0)
                    //     Text("Histórico (1 semana)").tag(1)
                    // }
                    // .pickerStyle(SegmentedPickerStyle())
                    // .padding()
                    //
                    // if pestanaSeleccionada == 1 {
                    //     HistoricoListView()
                    // }
                    // ─────────────────────────────────────────────────────────────
                }
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)

                    Text("Control de Fichajes")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Identifícate para acceder a la aplicación")
                        .foregroundColor(.gray)

                    if let errorMsg = authErrorMsg {
                        Text(errorMsg)
                            .foregroundColor(.red)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    Button(action: {
                        ejecutarAutenticacionInicial()
                    }) {
                        Text("Desbloquear")
                            .fontWeight(.bold)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 40)
                }
                .onAppear {
                    ejecutarAutenticacionInicial()
                }
            }
        }
    }

    func ejecutarAutenticacionInicial() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            let razon = "Identifícate para abrir la aplicación de fichajes."

            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: razon) { success, evaluationError in
                DispatchQueue.main.async {
                    if success {
                        self.isAuthenticated = true
                    } else {
                        self.authErrorMsg = "Autenticación requerida para acceder."
                    }
                }
            }
        } else {
            self.isAuthenticated = true
        }
    }
}

// ── HISTÓRICO — comentado hasta tener el SP listo ────────────────────────────

// struct RegistroDia: Identifiable {
//     let id = UUID()
//     let fechaDia: String
//     let horaEntrada: String
//     let horaSalida: String
//
//     var totalHoras: String {
//         let formatter = DateFormatter()
//         formatter.dateFormat = "HH:mm:ss"
//
//         guard let entradaDate = formatter.date(from: horaEntrada),
//               let salidaDate = formatter.date(from: horaSalida) else {
//             return "---"
//         }
//
//         let diferencia = salidaDate.timeIntervalSince(entradaDate)
//         if diferencia < 0 { return "---" }
//
//         let horas = Int(diferencia) / 3600
//         let minutos = (Int(diferencia) % 3600) / 60
//
//         return "\(horas)h \(minutos)m"
//     }
// }

// struct HistoricoListView: View {
//     let registrosSemana: [RegistroDia] = [
//         RegistroDia(fechaDia: "Lunes, 9 de Noviembre", horaEntrada: "08:30:15", horaSalida: "18:00:42"),
//         RegistroDia(fechaDia: "Viernes, 6 de Noviembre", horaEntrada: "08:28:00", horaSalida: "17:45:10"),
//         RegistroDia(fechaDia: "Jueves, 5 de Noviembre", horaEntrada: "08:31:22", horaSalida: "18:15:05"),
//         RegistroDia(fechaDia: "Miércoles, 4 de Noviembre", horaEntrada: "08:25:40", horaSalida: "17:50:30"),
//         RegistroDia(fechaDia: "Martes, 3 de Noviembre", horaEntrada: "08:30:00", horaSalida: "18:05:12")
//     ]
//
//     var body: some View {
//         ScrollView {
//             VStack(spacing: 16) {
//                 HStack {
//                     Text("Resumen semanal automático")
//                         .font(.subheadline)
//                         .foregroundColor(.secondary)
//                     Spacer()
//                 }
//                 .padding(.horizontal)
//
//                 ForEach(registrosSemana) { registro in
//                     VStack(alignment: .leading, spacing: 12) {
//                         HStack {
//                             Text(registro.fechaDia)
//                                 .font(.headline)
//                                 .foregroundColor(.primary)
//                             Spacer()
//                             Text(registro.totalHoras)
//                                 .font(.subheadline)
//                                 .fontWeight(.bold)
//                                 .foregroundColor(.blue)
//                         }
//
//                         Divider()
//
//                         HStack {
//                             Image(systemName: "arrow.right.circle.fill")
//                                 .foregroundColor(.green)
//                             Text("Entrada:")
//                             Spacer()
//                             Text(registro.horaEntrada)
//                                 .fontWeight(.semibold)
//                                 .foregroundColor(.green)
//                         }
//
//                         HStack {
//                             Image(systemName: "arrow.left.circle.fill")
//                                 .foregroundColor(.orange)
//                             Text("Salida:")
//                             Spacer()
//                             Text(registro.horaSalida)
//                                 .fontWeight(.semibold)
//                                 .foregroundColor(.orange)
//                         }
//                     }
//                     .padding()
//                     .background(Color(.systemGray6))
//                     .cornerRadius(12)
//                     .padding(.horizontal)
//                 }
//             }
//             .padding(.top, 16)
//         }
//     }
// }

// ─────────────────────────────────────────────────────────────────────────────
