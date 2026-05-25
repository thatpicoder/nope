//
//  ContentView.swift
//  nope!
//
//  Created by dylan on 5/24/26.
//

import SwiftUI
import UIKit

struct Obstacle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
}

struct ContentView: View {
    @State private var playerX: CGFloat = UIScreen.main.bounds.width / 2
    @State private var obstacles: [Obstacle] = []
    @State private var score = 0
    @State private var highScore = UserDefaults.standard.integer(forKey: "highscore")
    @State private var gameOver = false

    @State private var gameTimer: Timer?
    @State private var spawnTimer: Timer?
    @State private var moveTimer: Timer?

    let playerSize: CGFloat = 40
    let obstacleSize: CGFloat = 40

    let haptic = UINotificationFeedbackGenerator()

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            VStack {
                Text("score: \(score)")
                    .font(.system(size: 28, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.top, 20)

                Text("high score: \(highScore)")
                    .font(.system(size: 16, design: .monospaced))
                    .foregroundColor(.gray)

                Spacer()
            }

            ForEach(obstacles) { obstacle in
                Rectangle()
                    .fill(Color.red)
                    .frame(width: obstacleSize, height: obstacleSize)
                    .position(x: obstacle.x, y: obstacle.y)
            }

            Rectangle()
                .fill(Color.white)
                .frame(width: playerSize, height: playerSize)
                .position(
                    x: playerX,
                    y: UIScreen.main.bounds.height - 120
                )
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            if !gameOver {
                                let minX = playerSize / 2
                                let maxX = UIScreen.main.bounds.width - playerSize / 2

                                playerX = min(
                                    max(value.location.x, minX),
                                    maxX
                                )
                            }
                        }
                )

            if gameOver {
                ZStack {
                    Color.black.opacity(0.85)
                        .ignoresSafeArea()

                    VStack(spacing: 20) {
                        Text("game over")
                            .font(.system(size: 34, design: .monospaced))
                            .foregroundColor(.white)

                        Text("score: \(score)")
                            .font(.system(size: 22, design: .monospaced))
                            .foregroundColor(.white)

                        Button(action: {
                            restartGame()
                        }) {
                            Text("play again")
                                .font(.system(size: 20, design: .monospaced))
                                .padding()
                                .frame(width: 220)
                                .background(Color.white)
                                .foregroundColor(.black)
                                .cornerRadius(12)
                        }
                    }
                }
            }
        }
        .onAppear {
            startGame()
        }
    }

    func startGame() {
        gameOver = false
        score = 0
        obstacles.removeAll()

        gameTimer?.invalidate()
        spawnTimer?.invalidate()
        moveTimer?.invalidate()

        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if !gameOver {
                score += 1
            }
        }

        spawnTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { _ in
            if !gameOver {
                spawnObstacle()
            }
        }

        moveTimer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { _ in
            if !gameOver {
                moveObstacles()
            }
        }
    }

    func restartGame() {
        playerX = UIScreen.main.bounds.width / 2
        startGame()
    }

    func spawnObstacle() {
        let width = UIScreen.main.bounds.width
        let x = CGFloat.random(
            in: obstacleSize/2...(width - obstacleSize/2)
        )

        obstacles.append(
            Obstacle(
                x: x,
                y: -50
            )
        )
    }

    func moveObstacles() {
        let speed = CGFloat(5 + (score / 10))

        for index in obstacles.indices {
            obstacles[index].y += speed
        }

        obstacles.removeAll {
            $0.y > UIScreen.main.bounds.height + 100
        }

        checkCollision()
    }

    func checkCollision() {
        let playerRect = CGRect(
            x: playerX - playerSize / 2,
            y: UIScreen.main.bounds.height - 120 - playerSize / 2,
            width: playerSize,
            height: playerSize
        )

        for obstacle in obstacles {
            let obstacleRect = CGRect(
                x: obstacle.x - obstacleSize / 2,
                y: obstacle.y - obstacleSize / 2,
                width: obstacleSize,
                height: obstacleSize
            )

            if playerRect.intersects(obstacleRect) {
                die()
                return
            }
        }
    }

    func die() {
        gameOver = true

        haptic.notificationOccurred(.error)

        gameTimer?.invalidate()
        spawnTimer?.invalidate()
        moveTimer?.invalidate()

        if score > highScore {
            highScore = score
            UserDefaults.standard.set(score, forKey: "highscore")
        }
    }
}
