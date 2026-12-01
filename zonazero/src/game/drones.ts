import * as THREE from 'three'
import { RAPIER, type Physics } from '../engine/physics'
import type { DroneRoute } from './world'

type Enemy = {
  root: THREE.Group
  body: RAPIER.RigidBody
  route: DroneRoute
  hp: number
  alive: boolean
  respawn: number
  fireCooldown: number
  leftLeg: THREE.Mesh
  rightLeg: THREE.Mesh
  muzzle: THREE.Mesh
  shotReady: boolean
}

/** Inimigos terrestres simples: patrulham, perseguem e atiram no jogador. */
export class Drones {
  readonly group = new THREE.Group()
  private enemies: Enemy[] = []
  private totalCount = 0
  private killCount = 0

  constructor(physics: Physics, routes: DroneRoute[]) {
    const armor = new THREE.MeshStandardMaterial({ color: '#252c3b', roughness: 0.48, metalness: 0.35 })
    const shirt = new THREE.MeshStandardMaterial({ color: '#b84a3a', roughness: 0.7 })
    const skin = new THREE.MeshStandardMaterial({ color: '#bd8065', roughness: 0.8 })
    const dark = new THREE.MeshStandardMaterial({ color: '#151824', roughness: 0.5 })
    for (const route of routes) {
      const root = new THREE.Group()
      const body = new THREE.Mesh(new THREE.CapsuleGeometry(0.38, 0.72, 5, 10), shirt)
      body.position.y = 0.75
      const head = new THREE.Mesh(new THREE.SphereGeometry(0.3, 16, 10), skin)
      head.position.y = 1.52
      const vest = new THREE.Mesh(new THREE.BoxGeometry(0.78, 0.68, 0.34), armor)
      vest.position.set(0, 0.78, -0.03)
      const leftLeg = new THREE.Mesh(new THREE.BoxGeometry(0.2, 0.7, 0.2), dark)
      const rightLeg = leftLeg.clone()
      leftLeg.position.set(-0.2, 0.18, 0)
      rightLeg.position.set(0.2, 0.18, 0)
      const rifle = new THREE.Mesh(new THREE.BoxGeometry(0.12, 0.12, 0.85), dark)
      rifle.position.set(0.38, 0.83, -0.43)
      rifle.rotation.x = -0.1
      const muzzle = new THREE.Mesh(new THREE.SphereGeometry(0.08, 8, 6), new THREE.MeshBasicMaterial({ color: '#ffb64d' }))
      muzzle.position.set(0.38, 0.83, -0.9)
      muzzle.visible = false
      root.add(body, head, vest, leftLeg, rightLeg, rifle, muzzle)
      root.position.set(route.center.x + route.radius, route.center.y - 0.9, route.center.z)
      this.group.add(root)
      const rb = physics.addKinematic(root, RAPIER.ColliderDesc.capsule(0.62, 0.4))
      this.enemies.push({ root, body: rb, route, hp: 100, alive: true, respawn: 0, fireCooldown: 1 + Math.random() * 2, leftLeg, rightLeg, muzzle, shotReady: false })
    }
    this.totalCount = this.enemies.length
  }

  get total(): number { return this.totalCount }
  get kills(): number { return this.killCount }
  get alive(): number { return this.enemies.filter(e => e.alive).length }

  step(dt: number, rage: boolean, target: THREE.Vector3): void {
    for (const enemy of this.enemies) {
      if (!enemy.alive) {
        enemy.respawn -= dt
        if (enemy.respawn <= 0) {
          enemy.alive = true
          enemy.hp = 100
          enemy.root.visible = true
        }
        continue
      }
      const current = new THREE.Vector3(enemy.body.translation().x, enemy.body.translation().y, enemy.body.translation().z)
      const toPlayer = target.clone().sub(current).setY(0)
      const distance = toPlayer.length()
      let next = current
      if (distance < 24 && distance > 4) {
        toPlayer.normalize()
        next = current.addScaledVector(toPlayer, dt * (rage ? 2.4 : 1.25))
      } else if (distance >= 24) {
        enemy.route.phase += dt * 0.5
        next = new THREE.Vector3(enemy.route.center.x + Math.cos(enemy.route.phase) * enemy.route.radius, enemy.route.center.y - 0.9, enemy.route.center.z + Math.sin(enemy.route.phase) * enemy.route.radius)
      }
      enemy.body.setNextKinematicTranslation({ x: next.x, y: next.y, z: next.z })
      if (toPlayer.lengthSq() > 0.01) enemy.root.rotation.y = Math.atan2(toPlayer.x, toPlayer.z)
      enemy.fireCooldown -= dt
      if (enemy.fireCooldown <= 0) {
        enemy.fireCooldown = rage ? 1.0 : 1.7
        enemy.shotReady = true
        enemy.muzzle.visible = true
        window.setTimeout(() => { enemy.muzzle.visible = false }, 100)
      }
    }
  }

  /** Retorna a posição do inimigo atingido pelo disparo e aplica dano. */
  shoot(origin: THREE.Vector3, direction: THREE.Vector3): { hit: THREE.Vector3; killed: boolean } | null {
    let best: Enemy | undefined
    let bestDistance = 18
    for (const enemy of this.enemies) {
      if (!enemy.alive) continue
      const p = new THREE.Vector3(enemy.body.translation().x, enemy.body.translation().y + 0.8, enemy.body.translation().z)
      const to = p.sub(origin)
      const along = to.dot(direction)
      if (along < 0 || along > 22) continue
      const perpendicular = to.clone().addScaledVector(direction, -along).length()
      if (perpendicular < 1.0 && along < bestDistance) { best = enemy; bestDistance = along }
    }
    if (!best) return null
    const p = new THREE.Vector3(best.body.translation().x, best.body.translation().y + 0.8, best.body.translation().z)
    best.hp -= 50
    const killed = best.hp <= 0
    if (killed) {
      best.alive = false
      best.respawn = 999999
      best.root.visible = false
      this.killCount += 1
    }
    return { hit: p, killed }
  }

  hits(player: THREE.Vector3, playerRadius: number): THREE.Vector3[] {
    const out: THREE.Vector3[] = []
    for (const enemy of this.enemies) {
      if (!enemy.alive || !enemy.shotReady) continue
      enemy.shotReady = false
      const p = new THREE.Vector3(enemy.body.translation().x, enemy.body.translation().y + 0.8, enemy.body.translation().z)
      if (p.distanceTo(player) < 14 + playerRadius) {
        out.push(p)
      }
    }
    return out
  }

  animate(frameSeconds: number, rage: boolean): void {
    for (const enemy of this.enemies) {
      if (!enemy.alive) continue
      const t = performance.now() * 0.006 + enemy.root.id + frameSeconds * 0.01
      enemy.leftLeg.rotation.x = Math.sin(t) * 0.25
      enemy.rightLeg.rotation.x = -Math.sin(t) * 0.25
      enemy.root.scale.y = rage ? 1.04 : 1
    }
  }
}
