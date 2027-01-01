// Imita o navegador de dentro do Instagram no iPhone: WKWebView, identificação passada por argumento, barra em cima e embaixo. Não é o Instagram.
// Recebe os comandos do teste por uma porta local (simulador.mjs), porque o inspetor da Apple não enxerga a página da casca.
import UIKit
import WebKit

@main class App: UIResponder, UIApplicationDelegate {
  func application(_ app: UIApplication, configurationForConnecting s: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
    let c = UISceneConfiguration(name: "padrao", sessionRole: s.role); c.delegateClass = Cena.self; return c
  }
}

class Cena: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?
  func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
    guard let cena = scene as? UIWindowScene else { return }
    let w = UIWindow(windowScene: cena); w.rootViewController = Tela(); w.makeKeyAndVisible(); window = w
  }
}

class Tela: UIViewController, WKUIDelegate {
  var web: WKWebView!
  let porta = UserDefaults.standard.string(forKey: "porta") ?? "8130"
  let visita = UserDefaults.standard.string(forKey: "visita") ?? "0"

  override func viewDidLoad() {
    super.viewDidLoad(); view.backgroundColor = .white
    let conf = WKWebViewConfiguration(); conf.allowsInlineMediaPlayback = true; conf.websiteDataStore = .nonPersistent()
    let erros = "window.__erros = []; addEventListener('error', function (e) { if (e.message) __erros.push(String(e.message)); }); addEventListener('unhandledrejection', function (e) { __erros.push('Unhandled Promise: ' + (e.reason && e.reason.message || e.reason)); });"
    conf.userContentController.addUserScript(WKUserScript(source: erros, injectionTime: .atDocumentStart, forMainFrameOnly: true))
    web = WKWebView(frame: .zero, configuration: conf); web.customUserAgent = UserDefaults.standard.string(forKey: "ua"); web.uiDelegate = self
    let topo = UILabel(); topo.text = "Casca do Instagram"; topo.textAlignment = .center; topo.font = .boldSystemFont(ofSize: 15); topo.textColor = .black
    let pe = UILabel(); pe.text = "‹        ›        ⋯"; pe.textAlignment = .center; pe.font = .systemFont(ofSize: 20); pe.textColor = .black
    let partes: [UIView] = [topo, web, pe]
    for v in partes { v.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(v); v.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true; v.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true }
    let g = view.safeAreaLayoutGuide
    NSLayoutConstraint.activate([topo.topAnchor.constraint(equalTo: g.topAnchor), topo.heightAnchor.constraint(equalToConstant: 44), web.topAnchor.constraint(equalTo: topo.bottomAnchor), web.bottomAnchor.constraint(equalTo: pe.topAnchor), pe.heightAnchor.constraint(equalToConstant: 49), pe.bottomAnchor.constraint(equalTo: g.bottomAnchor)])
    proximo()
  }

  // Link de aba nova abre na própria página, como no Instagram.
  func webView(_ w: WKWebView, createWebViewWith c: WKWebViewConfiguration, for a: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
    w.load(a.request); return nil
  }

  // Busca um comando por vez: {"id": 1, "url": "..."} abre, {"id": 2, "js": "..."} roda e devolve o resultado em JSON.
  func proximo() {
    var r = URLRequest(url: URL(string: "http://127.0.0.1:\(porta)/proximo/\(visita)")!); r.timeoutInterval = 60
    URLSession.shared.dataTask(with: r) { dados, _, _ in
      DispatchQueue.main.async {
        guard let dados = dados, let o = try? JSONSerialization.jsonObject(with: dados) as? [String: Any], let id = o["id"] as? Int else {
          DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { self.proximo() }; return
        }
        if let u = o["url"] as? String, let url = URL(string: u) { self.web.load(URLRequest(url: url)); self.responde(id, nil, nil) }
        else if let js = o["js"] as? String { self.web.evaluateJavaScript(js) { valor, erro in self.responde(id, valor as? String, erro.map { String(describing: $0) }) } }
        else { self.responde(id, nil, "comando desconhecido") }
      }
    }.resume()
  }

  func responde(_ id: Int, _ valor: String?, _ erro: String?) {
    var r = URLRequest(url: URL(string: "http://127.0.0.1:\(porta)/resposta")!); r.httpMethod = "POST"
    var o: [String: Any] = ["id": id]; if let v = valor { o["v"] = v }; if let e = erro { o["erro"] = e }
    r.httpBody = try? JSONSerialization.data(withJSONObject: o)
    URLSession.shared.dataTask(with: r) { _, _, _ in DispatchQueue.main.async { self.proximo() } }.resume()
  }
}
