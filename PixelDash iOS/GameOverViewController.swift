import UIKit

class GameOverViewController: UIViewController {

    var score: CGFloat = 0
    var username: String?
    
    var isDataInserted = false

    func connectToSQL(runData: RunData) {
        let supabaseURL = "https://jpztbnzkpqbmwvvnefku.supabase.co"
        let supabaseAPIKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpwenRibnprcHFibXd2dm5lZmt1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3MzA3NDY0NjgsImV4cCI6MjA0NjMyMjQ2OH0.90peQrQ8dLCF1AAfARpCZOVXqWnvhqvcfGOUyK-_W_Q"
        let tableName = "leaderboard"
        let endpoint = "/rest/v1/\(tableName)"
        
        guard let url = URL(string: supabaseURL + endpoint) else {
            print("Invalid URL")
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("Bearer \(supabaseAPIKey)", forHTTPHeaderField: "Authorization") // Add your API key for authorization
        request.addValue("\(supabaseAPIKey)", forHTTPHeaderField: "apiKey") // Add your API key for authorization
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let dateFormatter = ISO8601DateFormatter()
        let formattedTime = dateFormatter.string(from: runData.time)

        let insertData: [String: Any] = [
            "username": runData.username,
            "score": runData.score,
            "time": formattedTime
        ]
        do {
            let postData = try JSONSerialization.data(withJSONObject: insertData, options: [])
            request.httpBody = postData
        }
        catch {
            print("Failed to create request body: \(error.localizedDescription)")
            return
        }
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    let alert = UIAlertController(
                        title: "Score Submitted",
                        message: "\(self.username ?? "Player")'s score of \(self.score) was not able to be submitted to the database. Please close and reopen the app.",
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "Close", style: .default, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                }
                return
            }
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 201 {
                DispatchQueue.main.async {
                    let alert = UIAlertController (
                        title: "Score Submitted",
                        message: "\(self.username ?? "Player")'s score of \(String(format: "%.2f", self.score)) was successfully submitted to the database! Congratulations.",
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "Close", style: .default, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                }
            }
            else {
                print("Request failed with response: \(response!)")
            }
        }.resume()
    }
    struct RunData: Codable {
        var username: String
        var score: CGFloat
        var time: Date
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard let rootVC = self.view?.window?.rootViewController else { return }
        if let presentedVC = rootVC.presentedViewController {
            print("Presented VC: \(presentedVC)")
        }
    }
    override func viewDidLoad() {
        if let username = username {
            print("Game OVER! " + username + " got a score of \(score)")
            super.viewDidLoad()
            if !isDataInserted {
                connectToSQL(runData: RunData(username: username, score: score, time: Date()))
//                isDataInserted = true
            }
            let backgroundImageView: UIImageView = {
                let imageView = UIImageView()
                imageView.translatesAutoresizingMaskIntoConstraints = false
                imageView.contentMode = .scaleAspectFill // Adjust the content mode
                return imageView
            }()
            
            backgroundImageView.image = UIImage(named: "GameOverBackground") // Replace with your image name
            view.addSubview(backgroundImageView)
            
            NSLayoutConstraint.activate([
                       backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                       backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                       backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
                       backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
                   ])
            
            
            
            let gameOverLabel = UILabel()
            gameOverLabel.text = "Game Over!"
            gameOverLabel.textColor = .white
            gameOverLabel.font = UIFont.systemFont(ofSize: 45)
            gameOverLabel.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(gameOverLabel)
            
            let usernameLabel = UILabel()
            usernameLabel.text = "Good job \(username)!"
            usernameLabel.textColor = .white
            usernameLabel.font = UIFont.systemFont(ofSize: 35)
            usernameLabel.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(usernameLabel)
            
            let scoreLabel = UILabel()
            scoreLabel.text = "Score: \(String(format: "%.2f", score))"
            scoreLabel.textColor = .white
            scoreLabel.font = UIFont.systemFont(ofSize: 30)
            scoreLabel.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(scoreLabel)
            
            let buttonSize = self.view.bounds.height / 6
            
            let restartButton = UIButton(type: .custom)
            restartButton.setImage(UIImage(systemName: "arrow.counterclockwise")?.withRenderingMode(.alwaysTemplate), for: .normal)
            restartButton.contentMode = .scaleAspectFit
            restartButton.contentVerticalAlignment = .fill
            restartButton.contentHorizontalAlignment = .fill
            restartButton.layer.cornerRadius = buttonSize / 2
            restartButton.addTarget(self, action: #selector(restartGame), for: .touchUpInside)
            restartButton.layer.masksToBounds = true
            restartButton.translatesAutoresizingMaskIntoConstraints = false
//            restartButton.backgroundColor = .red
            
            let goToleaderboard = UIButton(type: .custom)
            goToleaderboard.setImage(UIImage(systemName: "person.circle")?.withRenderingMode(.alwaysTemplate), for: .normal)
            goToleaderboard.contentMode = .scaleAspectFit
            goToleaderboard.contentVerticalAlignment = .fill
            goToleaderboard.contentHorizontalAlignment = .fill
            goToleaderboard.layer.cornerRadius = buttonSize / 2
            goToleaderboard.addTarget(self, action: #selector(leaderboard), for: .touchUpInside)
            goToleaderboard.layer.masksToBounds = true
            goToleaderboard.translatesAutoresizingMaskIntoConstraints = false
//            goToleaderboard.backgroundColor = .red

            // Add buttons to stack view
            let buttonStackView = UIStackView(arrangedSubviews: [restartButton, goToleaderboard])
            buttonStackView.axis = .horizontal
            buttonStackView.spacing = 20 // Adjust the spacing between buttons
            buttonStackView.alignment = .center
            buttonStackView.translatesAutoresizingMaskIntoConstraints = false
//
            view.addSubview(buttonStackView)

            // Set equal width and height constraints for both buttons
            NSLayoutConstraint.activate([
                restartButton.widthAnchor.constraint(equalToConstant: buttonSize),
                restartButton.heightAnchor.constraint(equalToConstant: buttonSize),
                
                goToleaderboard.widthAnchor.constraint(equalToConstant: buttonSize),
                goToleaderboard.heightAnchor.constraint(equalToConstant: buttonSize),
            ])

            NSLayoutConstraint.activate([
                gameOverLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                gameOverLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -60),
                
                usernameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                usernameLabel.topAnchor.constraint(equalTo: gameOverLabel.bottomAnchor, constant: 10),

                scoreLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                scoreLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 20),

                // Set constraints for the stack view
                buttonStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                buttonStackView.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 0)
            ])
        }
    }
    
    @objc private func restartGame() {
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
    @objc private func leaderboard() {
        print("Going to leaderboard!")
        self.isDataInserted = false
        
        guard let rootViewController = self.view?.window?.rootViewController else {
            return
        }

        rootViewController.presentedViewController?.dismiss(animated: false) {
            let newVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "LeaderboardController") as! LeaderboardController
            newVC.username = self.username
            newVC.modalPresentationStyle = .fullScreen
            rootViewController.present(newVC, animated: false, completion: nil)
        }
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .landscape
    }
    override var shouldAutorotate: Bool {
        return false
    }
    override var prefersStatusBarHidden: Bool {
        return true
    }
}

