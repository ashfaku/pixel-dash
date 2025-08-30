import UIKit
import SpriteKit
import SwiftUI

struct Leaderboard: View {
    var leaderboardData: [[String: Any]]
    var username: String
    
    @State private var loading: Bool = true
    @State private var rotation: Double = 0.0
    
    
    var body: some View {
        if loading {
            VStack {
                Circle()
                .trim(from: 0.2, to: 1.0)
                .stroke(Color.gray, lineWidth: 5)
                .frame(width: 50, height: 50)
                .rotationEffect(.degrees(rotation))
                .onAppear {
                    withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
                        rotation += 360
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        loading = false
                    }
                }
            }
        }
        else {
            Text("Leaderboard").font(.largeTitle).fontWeight(.bold);
            HStack {
                Spacer()
                Text("Username")
                Spacer()
                Text("Score")
                Spacer()
                Text("Time")
                Spacer()
            }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 20) {
                    ForEach((0..<leaderboardData.count).reversed(), id: \.self) { index in
                        if let username = leaderboardData[index]["username"] as? String,
                           let score = leaderboardData[index]["score"] as? Double,
                           let time = leaderboardData[index]["time"] as? String {
                            HStack {
                                Text("\(leaderboardData.count - index):")
                                    .font(.headline)
                                    .frame(width: 50, alignment: .leading)
                                Text(username)
                                    .font(.headline)
                                    .lineLimit(1)
                                    .frame(maxWidth: 100, alignment: .leading)
                                    .foregroundColor(username == self.username ? .red : .primary)
                                Spacer()
                                
                                Text("\(String(format: "%.2f", score))")
                                    .font(.subheadline)
                                    .frame(width: 50, alignment: .trailing)
                                Spacer()
                                Text("\(time)")
                                    .font(.subheadline)
                                    .frame(width: 70, alignment: .trailing)
                                Spacer()
                            }
                        } else {
                            Text("Invalid data")
                        }
                    }
                }

            }
            Button(action: {
                goToUsernamePage()
            }) {
                Label("Restart", systemImage: "arrow.counterclockwise") // Replace with your desired SF Symbol
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            .padding()
        }
    }
    func goToUsernamePage() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene, let window = windowScene.windows.first
        else {
            print("No window found")
            return
        }
        
        if let currentVC = window.rootViewController?.presentedViewController {
            currentVC.dismiss(animated: false) {
                self.reloadRootViewController(window: window)
            }
        } 
        else {
            print("Does it go here?")
            reloadRootViewController(window: window)
        }
    }

    private func reloadRootViewController(window: UIWindow) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let newRootViewController = storyboard.instantiateViewController(withIdentifier: "GameViewController")
        window.rootViewController = newRootViewController
        UIView.transition(with: window, duration: 0.5, options: .transitionFlipFromRight, animations: nil, completion: nil)
        window.makeKeyAndVisible()
    }
}


class LeaderboardController: UIViewController {
    
    var username: String?
    func retrieveLeaderboard(completion: @escaping ([[String: Any]]?) -> Void){
        let supabaseURL = "https://jpztbnzkpqbmwvvnefku.supabase.co"
        let supabaseAPIKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpwenRibnprcHFibXd2dm5lZmt1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3MzA3NDY0NjgsImV4cCI6MjA0NjMyMjQ2OH0.90peQrQ8dLCF1AAfARpCZOVXqWnvhqvcfGOUyK-_W_Q"
        let tableName = "leaderboard"
        let endpoint = "/rest/v1/\(tableName)?order=score"
        
        guard let url = URL(string: supabaseURL + endpoint) else {
            print("Invalid URL")
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("Bearer \(supabaseAPIKey)", forHTTPHeaderField: "Authorization")
        request.addValue("\(supabaseAPIKey)", forHTTPHeaderField: "apiKey")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error: \(error.localizedDescription)")
                completion(nil)
            }
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                if let data = data {
                    do {
                        if let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]] {
                            completion(jsonResponse)
                        }
                    } catch {
                        print("Failed to parse JSON: \(error)")
                    }
                }
            }
            else {
                print("Failed with response: \(response!)")
            }
        }.resume()
    }
    
    
    func displayLeaderboard(view: SKView, username: String) {
        var data: [[String : Any]] = [[:]]
        retrieveLeaderboard() { jsonResponse in
            if let jsonResponse = jsonResponse {
                data = jsonResponse
                for dictionary in data {
                    for (key, value) in dictionary {
                        print("key: \(key), val: \(value)")
                    }
                }

                // Perform UI-related tasks on the main thread
                DispatchQueue.main.async {
                    let swiftUIView = Leaderboard(leaderboardData: jsonResponse, username: username)

                    // Create a UIHostingController to host the SwiftUI view
                    let hostingController = UIHostingController(rootView: swiftUIView)

                    // Add the hostingController as a child
                    self.addChild(hostingController)
                    view.addSubview(hostingController.view)

                    // Set up the frame and constraints
                    hostingController.view.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
                        hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                        hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                        hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
                    ])

                    hostingController.didMove(toParent: self)
                }
            } else {
                print("Failed to parse JSON.")
            }
        }
    }
    override func viewDidLoad() {
        if let username = username {
            super.viewDidLoad()
            if let skView = self.view as? SKView {
                let leaderboardScene = LeaderboardScene(size: skView.bounds.size)
                leaderboardScene.scaleMode = .resizeFill
                print(username)
                skView.presentScene(leaderboardScene)

                skView.showsFPS = true
                skView.showsNodeCount = true
                displayLeaderboard(view: skView, username: username)
            }
        }
    }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    override var shouldAutorotate: Bool {
        return false
    }
    override var prefersStatusBarHidden: Bool {
        return true
    }
}

