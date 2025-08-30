

import SpriteKit
import Combine
import SwiftUI
import UIKit
import AVFAudio

class GameModel: ObservableObject {
    @Published var score: CGFloat = 0 // Score property with @Published

    func incrementScore(amount: CGFloat) {
        score += amount
    }
}
class DashScreen: SKScene, SKPhysicsContactDelegate {
    var audioPlayer: AVAudioPlayer?
    var background: SKSpriteNode?
    var maxVolume: CGFloat = 0.5
    
    var username: String?
    var player: SKSpriteNode!
    let texture1 = SKTexture(imageNamed: "StillPlayer")
    let texture2 = SKTexture(imageNamed: "LeftFootPlayer")
    let texture3 = SKTexture(imageNamed: "RightFootPlayer")
    let playerSpeed: CGFloat = 80.0
    var playerCanBeMoved: Bool = true
    var gameOver: Bool = false
    var scoreIncrease: CGFloat = 1.0
    
    
    var tiles: [SKSpriteNode] = []
    var tileSpeed: CGFloat = 100
    let tileDimension: CGFloat = 50.0
    var spawnInterval: TimeInterval = 1
    var lastSpawnTime: TimeInterval = 0.0
    var lowestTileYPosition: CGFloat = 0.0
    var speedUpFlag: Bool = false
    var speedUpScore: CGFloat = 5
    
    let enemyWidth: CGFloat = 30
    let enemyHeight: CGFloat = 45
    
    var scoreLabel: SKLabelNode!
    @ObservedObject var gameModel = GameModel()
    private var cancellable: AnyCancellable?
    private var timerCancellable: AnyCancellable?
    private var layoutTimerCancellable: AnyCancellable?
    
    var pauseButton: SKSpriteNode!
    var pause: Bool = false
    var ableToBePaused: Bool = true
    
    func playBackgroundMusic(fileName: String) {
        if let path = Bundle.main.path(forResource: fileName, ofType: nil) {
               let url = URL(fileURLWithPath: path)
               do {
                   audioPlayer = try AVAudioPlayer(contentsOf: url)
                   audioPlayer?.numberOfLoops = -1
                   audioPlayer?.play()
                   audioPlayer?.setVolume(Float(maxVolume), fadeDuration: 0)
               } catch {
                   print("Error loading audio file: \(error.localizedDescription)")
               }
           } else {
               print("Audio file not found")
           }
     }
    func setupButton() {
        pauseButton = SKSpriteNode(texture: SKTexture(imageNamed: "PauseIcon"), size: CGSize(width: 50, height: 50))
        pauseButton.position = CGPoint(x: self.frame.maxX * 0.9, y: self.frame.maxY * 0.85)
        self.addChild(pauseButton)

    }
    func setupScreen() {
        background = SKSpriteNode(imageNamed: "GameBackground")
        background?.position = CGPoint(x: self.frame.midX, y: self.frame.midY)
        background?.zPosition = -1
        background?.size = self.size
        background?.color = .red
        background?.colorBlendFactor = 0

        if let bg = background {
            self.addChild(bg)
        }
        scoreLabel = SKLabelNode(text: "Score: 0")
        scoreLabel.fontSize = 35
        scoreLabel.position = CGPoint(x: self.frame.midX / 4, y: self.frame.midY * 1.75)
        scoreLabel.fontColor = SKColor.red
        scoreLabel.fontName = "Arial-BoldMT"
        scoreLabel.preferredMaxLayoutWidth = self.frame.width / 4
    }
    func layout4() {
        let delay = SKAction.wait(forDuration: spawnInterval)
        let sequence = SKAction.sequence(
        [
             SKAction.run {
                  self.ableToBePaused = false
             },
             delay,
             SKAction.run {
                 self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
             },
             delay,
             SKAction.run {
                 self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
                 self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
             },
             delay,
             SKAction.run {
                 self.spawnLava(yPosition: self.lowestTileYPosition + 50.0, halfWidth: false)
                 self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
             },
             delay,
             SKAction.run {
                 self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
                 self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
             },
             delay,
             SKAction.run {
                 self.spawnLava(yPosition: self.lowestTileYPosition + 50.0, halfWidth: false)
                 self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
             },
             delay,
             SKAction.run {
                 self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
                 self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
             },
             delay,
             SKAction.run {
                 self.spawnLava(yPosition: self.lowestTileYPosition + 50.0, halfWidth: false)
                 self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
             },
             delay,
             SKAction.run {
                 self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
                 self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
             },
             delay,
             SKAction.run {
                 self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
             },
             SKAction.run {
                 self.ableToBePaused = true
             },
            ])
        self.run(sequence, withKey: "tileSequence")
    }
    func layout3() {
        let delay = SKAction.wait(forDuration: spawnInterval)
        let sequence = SKAction.sequence(
            [
                SKAction.run {
                    self.ableToBePaused = false
                },
                delay,
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
                },
                delay,
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
                },
                SKAction.wait(forDuration: spawnInterval * 0.75),
                SKAction.run {
                    self.spawnLava(yPosition: self.lowestTileYPosition + 50.0, halfWidth: true)
                },
                SKAction.wait(forDuration: spawnInterval * 0.75),
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 150.0)
                },
                SKAction.wait(forDuration: spawnInterval * 0.75),
                SKAction.run {
                    self.spawnLava(yPosition: self.lowestTileYPosition + 50.0, halfWidth: true)
                    self.spawnLava(yPosition: self.lowestTileYPosition + 100.0, halfWidth: true)
                },
                SKAction.wait(forDuration: spawnInterval * 0.75),
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 150.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 200.0)
                },
                SKAction.wait(forDuration: spawnInterval * 0.75),
                SKAction.run {
                    self.spawnLava(yPosition: self.lowestTileYPosition + 50.0, halfWidth: true)
                    self.spawnLava(yPosition: self.lowestTileYPosition + 100.0, halfWidth: true)
                    self.spawnLava(yPosition: self.lowestTileYPosition + 150.0 , halfWidth: true)
                },
                SKAction.wait(forDuration: spawnInterval * 0.75),
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 150.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 200.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 250.0)
                },
                delay,
                SKAction.run {
                    self.ableToBePaused = true
                },
            ])
        self.run(sequence, withKey: "tileSequence")
    }
    func layout2() {
        let delay = SKAction.wait(forDuration: spawnInterval)
        let sequence = SKAction.sequence(
            [
                SKAction.run {
                    self.ableToBePaused = false
                },
                delay,
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 250.0)

                },
                delay,
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 250.0)
                    self.spawnTileWithEnemy(yPosition: self.lowestTileYPosition + 50.0)

                },
                delay,
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 250.0)
                },
                delay,
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 250.0)
                },
                delay,
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 250.0)
                    self.spawnTileWithEnemy(yPosition: self.lowestTileYPosition + 50.0)

                },
                delay,
                SKAction.run {
                    self.ableToBePaused = true
                },
            ])
        self.run(sequence, withKey: "tileSequence")
    }
    func layout1() {
        self.spawnTile(yPosition: lowestTileYPosition + 50.0)
        
        let delay = SKAction.wait(forDuration: spawnInterval)
        let sequence = SKAction.sequence(
            [
                SKAction.run {
                    self.ableToBePaused = false
                },
                delay,
                SKAction.run {
                    self.spawnTileWithEnemy(yPosition: self.lowestTileYPosition + 100.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
                },
                delay,
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 150.0)
                    self.spawnLava(yPosition: self.lowestTileYPosition + 50.0, halfWidth: false)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 450.0)
                },
                delay,
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 150.0)
                    self.spawnTileWithEnemy(yPosition: self.lowestTileYPosition + 450.0)
                    self.spawnLava(yPosition: self.lowestTileYPosition + 50.0, halfWidth: false)
                    self.spawnLava(yPosition: self.lowestTileYPosition + 100.0, halfWidth: false)

                },
                delay,
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 150.0)
                    self.spawnLava(yPosition: self.lowestTileYPosition + 50.0, halfWidth: false)
                    self.spawnLava(yPosition: self.lowestTileYPosition + 100.0, halfWidth: false)

                    self.spawnTile(yPosition: self.lowestTileYPosition + 450.0)
                },
                delay,
                SKAction.run {
                    self.spawnTile(yPosition: self.lowestTileYPosition + 150.0)
                    self.spawnTileWithEnemy(yPosition: self.lowestTileYPosition + 200.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 450.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 50.0)
                    self.spawnTile(yPosition: self.lowestTileYPosition + 100.0)
                },
                delay,
                SKAction.run {
                    self.ableToBePaused = true
                }
            ])
        self.run(sequence, withKey: "tileSequence")
    }
    
    func playerLoad() {
        player = SKSpriteNode(imageNamed: "Player")
        player.position = CGPoint(x: self.frame.midX, y: self.frame.midY + 300)

        player.size = CGSize(width: 20, height: 60)

        player.physicsBody = SKPhysicsBody(rectangleOf: player.size)
        player.physicsBody?.isDynamic = true
        player.physicsBody?.affectedByGravity = true
        player.physicsBody?.allowsRotation = false
        player.physicsBody?.velocity = CGVector(dx: 0, dy: 0)
        player.physicsBody?.categoryBitMask = PhysicsCategory.player
        player.physicsBody?.collisionBitMask = PhysicsCategory.tile | PhysicsCategory.enemy
        player.physicsBody?.contactTestBitMask = PhysicsCategory.lava
        player.run(SKAction.repeatForever(SKAction.animate(with: [texture1, texture2, texture3], timePerFrame: 0.1)), withKey: "player_running")
        self.addChild(player)
    }
    func didBegin(_ contact: SKPhysicsContact) {
        let contactMask = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask
        
        if contactMask == (PhysicsCategory.player | PhysicsCategory.lava) {
            playerFallsIntoLava()
            pause = true
            pauseGame()
        }
    }
    func playerFallsIntoLava() {
        player.removeAllActions()
        
        playerCanBeMoved = false
        player.texture = SKTexture(imageNamed: "FrontFacingPlayer")
        player.physicsBody?.applyImpulse(CGVector(dx: 0, dy: 15))
        handlePlayerDeath()
    }

    func handlePlayerDeath() {
        print("Player died in lava!")
        presentGameOver()
    }
    func displayPauseWindow() {
        let blackBox = SKSpriteNode(
            color: UIColor.black.withAlphaComponent(0.5),
            size: CGSize(width: self.frame.width * 4 / 5, height: self.frame.height * 4 / 5)
        )
        blackBox.position = CGPoint(x: self.frame.midX, y: self.frame.midY)
        blackBox.name = "pause_settings_window"
        blackBox.zPosition = 10
        
        let label = SKLabelNode(text: "Music Adjuster")
        label.position.y = self.frame.midY / 3
        blackBox.addChild(label)
        
        let sliderLength =  SKSpriteNode(
//            texture: SKTexture(imageNamed: "SliderLength"),
            color: UIColor.blue,
            size: CGSize(width: self.frame.width * 2 / 5, height: self.frame.height / 10)
        )
        sliderLength.name = "slider_length"
        
        let slider = SKSpriteNode(
            color: UIColor.red,
            size: CGSize(width: 10, height: self.frame.height / 10)
        )
        slider.position.x -= sliderLength.size.width / 2
        slider.position.x += (sliderLength.size.width) * CGFloat(maxVolume)
        slider.name = "volume_control"
        sliderLength.addChild(slider)
        
        blackBox.addChild(sliderLength)

        self.addChild(blackBox)
    }
    func hidePauseWindow() {
        if let box = childNode(withName: "pause_settings_window") {
            box.removeFromParent()
        }
        audioPlayer?.setVolume(Float(maxVolume), fadeDuration: 0)
    }
    func pauseGame() {
        if let tileSequence = self.action(forKey: "tileSequence") {
            tileSequence.speed = 0
            self.isPaused = false
        }
        audioPlayer?.setVolume(0.0, fadeDuration: 0)
        displayPauseWindow()
        print(maxVolume)
        player.removeAction(forKey: "player_running")
        pauseButton.texture = SKTexture(imageNamed: "PlayIcon")
    }
    func resumeGame() {
        if let tileSequence = self.action(forKey: "tileSequence") {
            tileSequence.speed = 1
            lastSpawnTime = tileSequence.duration - tileSequence.speed
            self.isPaused = false
        }
        hidePauseWindow()
        audioPlayer?.setVolume(Float(maxVolume), fadeDuration: 0)
        pauseButton.texture = SKTexture(imageNamed: "PauseIcon")
        player.run(SKAction.repeatForever(SKAction.animate(with: [texture1, texture2, texture3], timePerFrame: 0.1)), withKey: "player_running")
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        let touch = touches.first
        let touchLocation = touch!.location(in: self)
        if let sliderLength = childNode(withName: "//slider_length"), let parentTouch = sliderLength.parent?.convert(touchLocation, from: self), sliderLength.contains(parentTouch) {
            print(parentTouch.x)
            if let slider = childNode(withName: "//volume_control") {
                slider.position.x = parentTouch.x
                maxVolume = (parentTouch.x + self.frame.width / 5) / 360.0
                if maxVolume < 0.03 {
                    maxVolume = 0
                }
                if maxVolume > 0.97 {
                    maxVolume = 1.0
                }
            }
        }
        if pauseButton != nil, pauseButton.contains(touchLocation) {
            if pause {
                resumeGame()
            }
            else {
                pauseGame()
            }
            pause = !pause
            return
        }
        if pause {
            return
        }
        else {
            if player != nil, let physics = player.physicsBody, physics.velocity.dy == 0 {
                playerJump(physics: physics)
            }
        }

    }
    func playerJump(physics: SKPhysicsBody) {
        physics.applyImpulse(CGVector(dx: 0, dy: 25))
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = touches.first {
            let touchLocation = touch.location(in: self)
            if playerCanBeMoved {
                updateMoveDirection(touchLocation: touchLocation)
            }
            if let slider = childNode(withName: "//volume_control"), let parentTouch = slider.parent?.convert(touchLocation, from: self), slider.contains(parentTouch) {
                if parentTouch.x < slider.position.x, slider.position.x > -1 * (self.frame.width / 5 - 50) {
                    slider.position.x -= (self.frame.width * 2 / 5) / 100
                    maxVolume -= 0.01
                }
                if parentTouch.x >= slider.position.x, slider.position.x < self.frame.width * 3 * 0.32 / 5 {
                    slider.position.x += (self.frame.width * 2 / 5) / 100
                    maxVolume += 0.01
                }
            }
        }
    }
    func updateMoveDirection(touchLocation: CGPoint) {
        if player == nil {
            return;
        }
        if pause {
            return
        }
        if touchLocation.x < player.position.x {
            player.physicsBody?.velocity = CGVector(dx: -playerSpeed*2, dy: player.physicsBody?.velocity.dy ?? 0)
        }
        else if touchLocation.x == player.position.x {
            player.physicsBody?.velocity = CGVector(dx: 0, dy: player.physicsBody?.velocity.dy ?? 0)
        }
        else {
            player.physicsBody?.velocity = CGVector(dx: playerSpeed*2, dy: player.physicsBody?.velocity.dy ?? 0)
        }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if player != nil && player.physicsBody != nil {
            player.physicsBody?.velocity = CGVector(dx: 0, dy: player.physicsBody?.velocity.dy ?? 0)
        }
    }
    func resetController() {
        playerCanBeMoved = true
        pause = false
        ableToBePaused = true
        gameOver = false
    }
    func changeGameSpeed(factor: Double) {
        tileSpeed *= factor
        spawnInterval /= factor
    }
    override func didMove(to view: SKView) {
        resetController()
        self.physicsWorld.contactDelegate = self
        playBackgroundMusic(fileName: "theory_of_everything.mp3")
        setupScreen()
        let delayAction = SKAction.wait(forDuration: 7.0)
        lowestTileYPosition = self.frame.midY / 3

        let setupPlayerAction = SKAction.run {
            self.playerLoad()
            self.setupButton()
            self.addChild(self.scoreLabel)
            self.cancellable = self.gameModel.$score
            .receive(on: RunLoop.main)
            .sink {
                [weak self] newScore in self?.scoreLabel.text = "Score: \(String(format: "%.2f", newScore))"
            }
            self.timerCancellable = Timer.publish(every: 1.0, on: RunLoop.main, in: .common)
                .autoconnect()
                .sink { 
                    [weak self] _ in
                    guard let self = self else { return }
                    if !self.pause {
                        self.gameModel.incrementScore(amount: scoreIncrease)
                }
            }
        }

        let sequence = SKAction.sequence([delayAction, setupPlayerAction])

        self.run(sequence)
        lastSpawnTime = 0.0
        
        layoutTimerCancellable = Timer.publish(every: 9.0, on: RunLoop.main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
            guard let self = self else { return }
            
            if !self.pause {
                ableToBePaused = false
                let layouts: [() -> Void] = [self.layout1, self.layout2, self.layout3, self.layout4]
                let randomIndex = Int(arc4random_uniform(UInt32(layouts.count)))
                layouts[randomIndex]()
                ableToBePaused = true
            }
        }
    }
    private func presentGameOver() {
        audioPlayer?.stop()
 
        guard let rootVC = self.view?.window?.rootViewController else { return }
        if let dashViewController = rootVC.presentedViewController as? DashViewController {
            print("Presented: \(dashViewController)")
            let newVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "GameOverViewController") as! GameOverViewController
            newVC.score = Double(gameModel.score)
            newVC.username = username
            newVC.modalPresentationStyle = .fullScreen
            rootVC.dismiss(animated: false) {
                rootVC.present(newVC, animated: false, completion: nil)
            }
        }
        else {
            if let vc = rootVC.presentedViewController {
                print(vc)
                print("Not working")
            }
        }
    }
    override func update(_ currentTime: TimeInterval) {
        
        if gameModel.score >= speedUpScore, !speedUpFlag, (self.action(forKey: "tileSequence") == nil)  {
//            layoutTimerCancellable?.cancel()
            if ableToBePaused {
                changeGameSpeed(factor: 1.33)
                scoreIncrease *= 1.33
//                layoutTimerCancellable = Timer.publish(every: 7.0, on: RunLoop.main, in: .common)
//                    .autoconnect()
//                    .sink { [weak self] _ in
//                        guard let self = self else { return }
//
//                        if !self.pause {
//                            let layouts: [() -> Void] = [self.layout1, self.layout2, self.layout3, self.layout4]
//                            let randomIndex = Int(arc4random_uniform(UInt32(layouts.count)))
//                            layouts[randomIndex]()
//                        }
//                    }
                background?.colorBlendFactor = (background?.colorBlendFactor ?? 0) + 0.1
//                speedUpFlag = true
                speedUpScore *= 4
            }
            else {
                print("Waiting for layout to finish")
            }
        }
        if player != nil, (player.position.x < -15 || player.position.y < 0), !gameOver {
            pause = true
            presentGameOver()
            gameOver = true
            return
        }
        if pause {
            return
        }
        if currentTime - lastSpawnTime > spawnInterval {
            spawnTile(yPosition: lowestTileYPosition)
            lastSpawnTime = currentTime
        }
        
        for (index, tile) in tiles.enumerated().reversed() {
            tile.position.x -= tileSpeed * CGFloat(1.0 / 60.0)
            
            if tile.position.x < -tileDimension / 2 {
                tile.removeFromParent()
                tiles.remove(at: index)
            }
        }
        tiles.removeAll { $0.parent == nil }
    }
    struct PhysicsCategory {
        static let player: UInt32 = 0x1 << 0
        static let tile: UInt32 = 0x1 << 1
        static let enemy: UInt32 = 0x1 << 2
        static let lava: UInt32 = 0x1 << 3
    }
    func spawnTile(yPosition: CGFloat) {
        let tile = SKSpriteNode(imageNamed: "TileImage")
        tile.position = CGPoint(x: self.frame.maxX, y: yPosition)
        tile.size = CGSize(width: tileDimension * 2, height: tileDimension)

        tile.physicsBody = SKPhysicsBody(rectangleOf: tile.size)
        tile.physicsBody?.isDynamic = false
        tile.physicsBody?.affectedByGravity = false
        tile.physicsBody?.allowsRotation = false
        
        tile.physicsBody?.categoryBitMask = PhysicsCategory.tile
        tile.physicsBody?.collisionBitMask = PhysicsCategory.player
        tile.physicsBody?.contactTestBitMask = 0

        self.addChild(tile)
        tiles.append(tile)
    }
    func spawnLava(yPosition: CGFloat, halfWidth: Bool) {
        let lava = SKSpriteNode(imageNamed: "Lava")
        lava.position = CGPoint(x: self.frame.maxX, y: yPosition)
        if halfWidth {
            lava.size = CGSize(width: tileDimension, height: tileDimension)
        }
        else {
            lava.size = CGSize(width: tileDimension * 2, height: tileDimension)
        }
        lava.physicsBody = SKPhysicsBody(rectangleOf: lava.size)
        lava.physicsBody?.isDynamic = false
        lava.physicsBody?.affectedByGravity = false
        lava.physicsBody?.allowsRotation = false
        
        lava.physicsBody?.categoryBitMask = PhysicsCategory.lava
        lava.physicsBody?.collisionBitMask = PhysicsCategory.player
        lava.physicsBody?.contactTestBitMask = PhysicsCategory.player
        lava.run(SKAction.repeatForever(SKAction.animate(with: [SKTexture(imageNamed: "Lava"), SKTexture(imageNamed: "Lava1"), SKTexture(imageNamed: "Lava2")], timePerFrame: 0.1)))
        self.addChild(lava)
        tiles.append(lava)
    }
    func spawnTileWithEnemy(yPosition: CGFloat) {
        let tile = SKSpriteNode(imageNamed: "TileImage")
        tile.position = CGPoint(x: self.frame.maxX, y: yPosition)
        tile.size = CGSize(width: tileDimension * 2, height: tileDimension)

        tile.physicsBody = SKPhysicsBody(rectangleOf: tile.size)
        tile.physicsBody?.isDynamic = false
        tile.physicsBody?.affectedByGravity = false
        tile.physicsBody?.allowsRotation = false

        tile.physicsBody?.categoryBitMask = PhysicsCategory.tile
        tile.physicsBody?.collisionBitMask = PhysicsCategory.player
        tile.physicsBody?.contactTestBitMask = 0
        
        self.addChild(tile)
        tiles.append(tile)
        
        let enemy = SKSpriteNode(imageNamed: "EnemyImage")
        enemy.position = CGPoint(x: tile.size.width / 2, y: tile.size.height + enemyHeight / 3)
        enemy.size = CGSize(width: enemyWidth, height: enemyHeight)

        // Add a physics body to the enemy
        enemy.physicsBody = SKPhysicsBody(rectangleOf: enemy.size)
        enemy.physicsBody?.isDynamic = true
        enemy.physicsBody?.affectedByGravity = true
        enemy.physicsBody?.allowsRotation = false
        
        // Set collision categories for the enemy
        enemy.physicsBody?.categoryBitMask = PhysicsCategory.enemy
        enemy.physicsBody?.collisionBitMask = PhysicsCategory.player | PhysicsCategory.tile
        enemy.physicsBody?.contactTestBitMask = PhysicsCategory.player
        
        let walkingTexturesLeft = [
            SKTexture(imageNamed: "StillEnemyLeft"), // Image for facing left
            SKTexture(imageNamed: "WalkingEnemyLeft") // Walking image for facing left
        ]
        let walkingTexturesRight = [
            SKTexture(imageNamed: "StillEnemyRight"), // Image for facing right
            SKTexture(imageNamed: "WalkingEnemyRight") // Walking image for facing right
        ]
        
        let moveDistance: CGFloat = tileDimension * 2
        let moveTime: TimeInterval = 1.0
        let moveForever = SKAction.repeatForever(
            SKAction.sequence([
                SKAction.group([SKAction.moveBy(x: -moveDistance, y: 0, duration: moveTime),
                SKAction.animate(with: walkingTexturesLeft, timePerFrame: 0.1)]),
                SKAction.group([SKAction.moveBy(x: moveDistance, y: 0, duration: moveTime),
                SKAction.animate(with: walkingTexturesRight, timePerFrame: 0.1)])
            ]
        ))
        enemy.run(moveForever)
        tile.addChild(enemy)
    }

}

#if os(iOS) || os(tvOS)
// Touch-based event handling
extension DashScreen{
}
#endif

#if os(OSX)
// Mouse-based event handling
extension DashScreen{
}
#endif

