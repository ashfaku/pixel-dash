//
//  GameViewController.swift
//  PixelDash iOS
//
//  Created by Ashfak Uddin.
//

import UIKit
import SpriteKit
import GameplayKit

class DashViewController: UIViewController {
    var username: String?

    func dashScreen() {
        let scene = DashScreen(size: self.view.bounds.size)
        scene.username = username
        let skView = self.view as! SKView
        skView.presentScene(scene)
        skView.ignoresSiblingOrder = true
        skView.showsFPS = true
        skView.showsNodeCount = true
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        dashScreen()
    }
    // Override this method to force portrait orientation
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
