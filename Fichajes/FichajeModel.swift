import Foundation

struct EstadoUsuarioResponse: Codable {
    let usuario: Int
    let nombreUsuario: String?
    let proximoEsEntrada: Bool
    let ultimoTipo: String?
    let ultimaFechahora: String?
    
    enum CodingKeys: String, CodingKey {
        case usuario
        case nombreUsuario = "nombre_usuario"
        case proximoEsEntrada = "proximo_es_entrada"
        case ultimoTipo = "ultimo_tipo"
        case ultimaFechahora = "ultima_fechahora"
    }
}

struct FichajeRequest: Codable {
    let usuario: Int
    let entrada: Bool
    let fechahora: String
}
