// Imita o navegador de dentro do Instagram no iPhone: WKWebView, identificação passada por argumento, barra em cima e embaixo. Não é o Instagram.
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

class Tela: UIViewController {
  override func viewDidLoad() {
    super.viewDidLoad(); view.backgroundColor = .white
    let conf = WKWebViewConfiguration(); conf.allowsInlineMediaPlayback = true
    let web = WKWebView(frame: .zero, configuration: conf); web.customUserAgent = UserDefaults.standard.string(forKey: "ua"); web.isInspectable = true
    let topo = UILabel(); topo.text = "Casca do Instagram"; topo.textAlignment = .center; topo.font = .boldSystemFont(ofSize: 15); topo.textColor = .black
    let pe = UILabel(); pe.text = "‹        ›        ⋯"; pe.textAlignment = .center; pe.font = .systemFont(ofSize: 20); pe.textColor = .black
    for v in [topo, web, pe] as [UIView] { v.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(v); v.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true; v.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true }
    let g = view.safeAreaLayoutGuide
    NSLayoutConstraint.activate([topo.topAnchor.constraint(equalTo: g.topAnchor), topo.heightAnchor.constraint(equalToConstant: 44), web.topAnchor.constraint(equalTo: topo.bottomAnchor), web.bottomAnchor.constraint(equalTo: pe.topAnchor), pe.heightAnchor.constraint(equalToConstant: 49), pe.bottomAnchor.constraint(equalTo: g.bottomAnchor)])
    web.loadHTMLString("<!doctype html><title>casca</title><p>pronta</p>", baseURL: URL(string: "http://127.0.0.1/"))
  }
}
