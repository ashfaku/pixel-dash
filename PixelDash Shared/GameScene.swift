//
//  GameScene.swift
//  PixelDash Shared
//
//  Created by Ashfak Uddin on 10/29/24.
//

import SpriteKit
import Foundation
class HomeScreen: SKScene {
    override func didMove(to view: SKView) {
    }

    override func update(_ currentTime: TimeInterval) {

    }
}

#if os(iOS) || os(tvOS)
// Touch-based event handling
extension HomeScreen{
}
#endif

#if os(OSX)
// Mouse-based event handling
extension HomeScreen{
}
#endif

