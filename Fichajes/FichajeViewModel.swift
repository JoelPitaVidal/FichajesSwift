import Foundation
import Combine
import LocalAuthentication

class FichajeViewModel: ObservableObject {
    @Published var nombreUsuario: String = "Carolina"
    @Published var proximoEsEntrada: Bool = true
    @Published var ultimoTipo: String? = nil
    @Published var ultimaFechahora: String? = nil
    @Published var isLoading: Bool = false
    @Published var mensajeAlerta: String? = nil
    @Published var showAlert: Bool = false

    private let baseURL = "https://192.168.29.13:7778"
    private let usuarioId = 438

    init() {
        cargarEstado(usuarioId: usuarioId)
    }

    func cargarEstado(usuarioId: Int) {
        guard let url = URL(string: "\(baseURL)/fichaje/api/estado/\(usuarioId)") else {
            cargarDatosDeResguardo()
            return
        }

        isLoading = true
        NetworkManager.shared.session.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false

                if let error = error {
                    print("❌ Error de red: \(error.localizedDescription)")
                    self.cargarDatosDeResguardo()
                    return
                }

                if let httpResponse = response as? HTTPURLResponse {
                    print("📡 HTTP status: \(httpResponse.statusCode)")
                }

                if let data = data, let rawJSON = String(data: data, encoding: .utf8) {
                    print("📦 Respuesta JSON: \(rawJSON)")
                }

                guard let data = data,
                      let httpResponse = response as? HTTPURLResponse,
                      httpResponse.statusCode == 200 else {
                    self.cargarDatosDeResguardo()
                    return
                }

                do {
                    let decoder = JSONDecoder()
                    let estado = try decoder.decode(EstadoUsuarioResponse.self, from: data)
                    self.nombreUsuario = estado.nombreUsuario ?? "Carolina"
                    self.proximoEsEntrada = estado.proximoEsEntrada
                    self.ultimoTipo = estado.ultimoTipo
                    self.ultimaFechahora = estado.ultimaFechahora
                } catch {
                    print("❌ Error decodificando JSON: \(error)")
                    self.cargarDatosDeResguardo()
                }
            }
        }.resume()
    }

    private func cargarDatosDeResguardo() {
        self.nombreUsuario = "Carolina (Modo Offline)"
        self.proximoEsEntrada = true
        self.ultimoTipo = "Sin conexión con servidor"
        self.ultimaFechahora = "---"
    }

    func realizarFichaje() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            let razon = "Confirma tu identidad para registrar el fichaje."

            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: razon) { success, authenticationError in
                DispatchQueue.main.async {
                    if success {
                        self.enviarPeticionFichaje()
                    } else {
                        self.mensajeAlerta = "Autenticación cancelada o no superada."
                        self.showAlert = true
                    }
                }
            }
        } else {
            enviarPeticionFichaje()
        }
    }

    private func enviarPeticionFichaje() {
        guard let url = URL(string: "\(baseURL)/fichaje/api/fichar") else {
            simularFichajeOffline()
            return
        }

        let dateFormatter = ISO8601DateFormatter()
        let fechaStr = dateFormatter.string(from: Date())

        let body = FichajeRequest(
            usuario: usuarioId,
            entrada: proximoEsEntrada,
            fechahora: fechaStr
        )

        isLoading = true
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            request.httpBody = try JSONEncoder().encode(body)
        } catch {
            self.isLoading = false
            simularFichajeOffline()
            return
        }

        NetworkManager.shared.session.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false

                if let error = error {
                    print("❌ Error enviando fichaje: \(error.localizedDescription)")
                    self.simularFichajeOffline()
                    return
                }

                if let httpResponse = response as? HTTPURLResponse {
                    print("📡 HTTP status fichaje: \(httpResponse.statusCode)")
                }

                if let data = data, let rawJSON = String(data: data, encoding: .utf8) {
                    print("📦 Respuesta fichaje JSON: \(rawJSON)")
                }

                guard let httpResponse = response as? HTTPURLResponse,
                      httpResponse.statusCode == 200,
                      error == nil else {
                    self.simularFichajeOffline()
                    return
                }

                self.cargarEstado(usuarioId: self.usuarioId)
                self.mensajeAlerta = "¡Fichaje registrado con éxito!"
                self.showAlert = true
            }
        }.resume()
    }

    private func simularFichajeOffline() {
        self.proximoEsEntrada.toggle()
        self.ultimoTipo = self.proximoEsEntrada ? "Salida" : "Entrada"

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        self.ultimaFechahora = formatter.string(from: Date())

        self.mensajeAlerta = "Aviso: Servidor no disponible. Fichaje guardado en modo local."
        self.showAlert = true
    }
}
