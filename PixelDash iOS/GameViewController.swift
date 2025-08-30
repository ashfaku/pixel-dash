import UIKit
import SpriteKit
import GameplayKit

class GameViewController: UIViewController, UIPickerViewDelegate, UIPickerViewDataSource {
    var username: UITextField!
    var otherViews: [UIView] = [] // To track all other views to hide when keyboard shows
    var storedUsernames: [String] {
         get {
             UserDefaults.standard.array(forKey: "usernames") as? [String] ?? []
         }
         set {
             UserDefaults.standard.set(newValue, forKey: "usernames")
         }
     }

    // Button tapped action
    @objc func buttonTapped() {
        if let text = username.text, !text.isEmpty, text.count > 4 {
            if let rootVC = self.view?.window?.rootViewController {
                if !storedUsernames.contains(text) {
                    storedUsernames.append(text)
                }
                
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                let newVC = storyboard.instantiateViewController(withIdentifier: "DashViewController") as! DashViewController
                newVC.username = text
                newVC.modalPresentationStyle = .fullScreen
                rootVC.present(newVC, animated: false, completion: nil)
            }
        }
        else {
            if let text = username.text {
                print("No text entered.")
                let alert = UIAlertController(title: "Invalid username", message: "Enter a username with at least five characters. Your username has \(text.count) characters.", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "Close", style: .default, handler: nil))
                self.present(alert, animated: true, completion: nil)
            }
        }
    }

    // Setup home screen
    func setupHomeScreen() {
        print("----")
        print(storedUsernames)
        let scene = HomeScreen(size: self.view.bounds.size)
        let skView = self.view as! SKView
        skView.presentScene(scene)
        skView.ignoresSiblingOrder = true
        skView.showsFPS = true
        skView.showsNodeCount = true

        let backgroundImageView = UIImageView(image: UIImage(named: "IntroBackground"))
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundImageView)

        // Create the label
        let label = UILabel()
        label.text = "Pixel Dash"
        label.font = UIFont.boldSystemFont(ofSize: 50)
        label.textColor = .red
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)

        // Create the semi-transparent box behind the label
        let boxView = UIView()
        boxView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        boxView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(boxView)

        // Create the username text field
        username = UITextField()
        username.borderStyle = .roundedRect
        username.placeholder = "Enter your text here"
        username.font = UIFont.systemFont(ofSize: 18)
        username.textAlignment = .center
        username.translatesAutoresizingMaskIntoConstraints = false
        username.delegate = self // Set the delegate
        view.addSubview(username)

        // Create the button
        let button = UIButton(type: .system)
        button.setImage(UIImage(named: "PlayIcon"), for: .normal)
        button.setTitleColor(UIColor.white, for: .normal)
        button.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        button.layer.cornerRadius = self.view.bounds.height / 20 // Set corner radius to half of the button's height
        button.layer.masksToBounds = true
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)
        view.addSubview(button)

        let boxWidth: CGFloat = 300
        let boxHeight: CGFloat = 100

        let dropdown = UIButton(primaryAction: nil)
        if storedUsernames.count > 0 {
            var menuChildren: [UIMenuElement] = []
            for store in storedUsernames {
                menuChildren.append(UIAction(title: store, handler: { (action: UIAction) in
                    self.username.text = action.title
                }))
            }
            dropdown.menu = UIMenu(options: .displayInline, children: menuChildren)
            dropdown.showsMenuAsPrimaryAction = true
            dropdown.changesSelectionAsPrimaryAction = true
            dropdown.backgroundColor = UIColor.systemRed
            dropdown.layer.cornerRadius = 10
            dropdown.layer.borderWidth = 2
            dropdown.translatesAutoresizingMaskIntoConstraints = false

            view.addSubview(dropdown)
            print("Went here")
            otherViews = [backgroundImageView, label, boxView, button, dropdown]
            NSLayoutConstraint.activate([
                backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
                backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

                boxView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                boxView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -100),
                boxView.widthAnchor.constraint(equalToConstant: boxWidth),
                boxView.heightAnchor.constraint(equalToConstant: boxHeight),

                label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: boxView.centerYAnchor),
                
                username.topAnchor.constraint(equalTo: boxView.bottomAnchor, constant: 20),
                username.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                username.widthAnchor.constraint(equalToConstant: view.bounds.width - 40),
    
                dropdown.topAnchor.constraint(equalTo: username.bottomAnchor, constant: 20),
                dropdown.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                dropdown.widthAnchor.constraint(equalToConstant: view.bounds.width / 4),
                
                button.topAnchor.constraint(equalTo: username.bottomAnchor, constant: 60),
                button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                button.widthAnchor.constraint(equalToConstant: view.bounds.height / 10),
                button.heightAnchor.constraint(equalToConstant: view.bounds.height / 10)
            ])
        }
        else {
            otherViews = [backgroundImageView, label, boxView, button]
            NSLayoutConstraint.activate([
                backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
                backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

                boxView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                boxView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -100),
                boxView.widthAnchor.constraint(equalToConstant: boxWidth),
                boxView.heightAnchor.constraint(equalToConstant: boxHeight),

                label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: boxView.centerYAnchor),
                
                username.topAnchor.constraint(equalTo: boxView.bottomAnchor, constant: 20),
                username.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                username.widthAnchor.constraint(equalToConstant: view.bounds.width - 40),
                
                button.topAnchor.constraint(equalTo: username.bottomAnchor, constant: 40),
                button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                button.widthAnchor.constraint(equalToConstant: view.bounds.height / 10),
                button.heightAnchor.constraint(equalToConstant: view.bounds.height / 10)
            ])
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupHomeScreen()
    }

    // Handle rotation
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

// MARK: - UITextFieldDelegate
extension GameViewController: UITextFieldDelegate {
    // When the user presses the Return key
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        // Dismiss the keyboard
        textField.resignFirstResponder()

        // Restore UI (show other views if hidden)
        for view in otherViews {
            view.isHidden = false
        }

        // Reset text field's position
        UIView.animate(withDuration: 0.3) {
            self.username.transform = .identity
        }

        return true
    }

    // Adjust UI when the keyboard appears
    func textFieldDidBeginEditing(_ textField: UITextField) {
        // Hide other views when the keyboard appears
        for view in otherViews {
            view.isHidden = true
        }

        // Animate the text field to stay above the keyboard
        UIView.animate(withDuration: 0.3) {
            self.username.transform = CGAffineTransform(translationX: 0, y: -150) // Adjust as needed
        }
    }
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    // Return the number of rows in the picker view (based on stored usernames)
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return storedUsernames.count
    }

    // Set the title for each row in the picker view (display usernames)
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return storedUsernames[row]
    }

    // Handle selection of a username from the picker view
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        let selectedUsername = storedUsernames[row]
        username.text = selectedUsername // Set the username text field to the selected value
    }
}
