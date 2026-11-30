import Foundation
import Security

class NetworkManager: NSObject, URLSessionDelegate {
    static let shared = NetworkManager()

    lazy var session: URLSession = {
        let config = URLSessionConfiguration.default
        return URLSession(configuration: config, delegate: self, delegateQueue: nil)
    }()

    func urlSession(_ session: URLSession,
                    didReceive challenge: URLAuthenticationChallenge,
                    completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {

        let protectionSpace = challenge.protectionSpace

        // mTLS — certificado de cliente
        if protectionSpace.authenticationMethod == NSURLAuthenticationMethodClientCertificate {
            guard let certPath = Bundle.main.path(forResource: "cliente_ios", ofType: "p12"),
                  let p12Data = try? Data(contentsOf: URL(fileURLWithPath: certPath)) else {
                print("❌ cliente_ios.p12 no encontrado en el bundle — revisa Target Membership")
                completionHandler(.cancelAuthenticationChallenge, nil)
                return
            }

            let options: [String: Any] = [kSecImportExportPassphrase as String: "1234"]
            var importedItems: CFArray?
            let status = SecPKCS12Import(p12Data as CFData, options as CFDictionary, &importedItems)

            guard status == errSecSuccess,
                  let items = importedItems as? [[String: Any]],
                  let firstItem = items.first else {
                print("❌ Error importando cliente_ios.p12 — status: \(status)")
                completionHandler(.cancelAuthenticationChallenge, nil)
                return
            }

            let identity = firstItem[kSecImportItemIdentity as String] as! SecIdentity
            let credential = URLCredential(identity: identity, certificates: nil, persistence: .forSession)
            print("✅ Certificado de cliente cargado correctamente")
            completionHandler(.useCredential, credential)
            return
        }

        // Certificado del servidor — acepta certs autofirmados
        if protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust {
            guard let trust = protectionSpace.serverTrust else {
                completionHandler(.performDefaultHandling, nil)
                return
            }
            print("✅ Aceptando certificado de servidor (autofirmado permitido)")
            completionHandler(.useCredential, URLCredential(trust: trust))
            return
        }

        completionHandler(.performDefaultHandling, nil)
    }
}
