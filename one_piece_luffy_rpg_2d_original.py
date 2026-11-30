import pygame
import math
import random

pygame.init()

# Configuracao da tela adaptavel (em pe ou deitado)
info = pygame.display.Info()
W = info.current_w if info.current_w > 0 else 800
H = info.current_h if info.current_h > 0 else 600
screen = pygame.display.set_mode((W, H), pygame.RESIZABLE)
pygame.display.set_caption("One Piece - Luffy RPG Mobile")
clock = pygame.time.Clock()

# Cores
OCEAN_BLUE = (18, 95, 165)
OCEAN_LIGHT = (45, 145, 215)
SAND = (238, 214, 160)
GRASS = (68, 168, 75)
GRASS_DARK = (48, 135, 55)
WOOD = (139, 90, 43)
WOOD_DARK = (95, 58, 24)
WHITE = (255, 255, 255)
BLACK = (15, 15, 20)
RED = (220, 40, 40)
GOLD = (255, 215, 0)
SKIN = (255, 205, 165)
BLUE_SHORTS = (35, 85, 185)
MARINE_BLUE = (25, 70, 150)
MARINE_WHITE = (242, 245, 250)
HAKI_BLACK = (25, 20, 35)
HAKI_RED = (200, 30, 50)
BTN_BG = (30, 35, 50)
BTN_ACTIVE = (240, 170, 30)

# Cache de fontes para evitar lag/travamento
FONT_CACHE = {}
def get_font(size):
    if size not in FONT_CACHE:
        FONT_CACHE[size] = pygame.font.SysFont("arial", size, bold=True)
    return FONT_CACHE[size]


# Sons de golpes gerados pelo proprio jogo (nao precisa baixar arquivos).
# A fala usa o sintetizador do Android, quando o Pydroid disponibiliza o Plyer.
SOUND_BANK = {}
try:
    pygame.mixer.init()
    import io
    import wave
    import struct

    def make_sweep_sound(start_hz, end_hz, duration, volume=0.35, noise=0.0):
        sample_rate = 22050
        frames = int(sample_rate * duration)
        raw = bytearray()
        phase = 0.0
        for i in range(frames):
            t = i / max(1, frames - 1)
            freq = start_hz + (end_hz - start_hz) * t
            phase += 2.0 * math.pi * freq / sample_rate
            envelope = (1.0 - t) ** 2
            value = math.sin(phase) * envelope
            if noise:
                value = value * (1.0 - noise) + random.uniform(-1, 1) * noise
            sample = int(max(-1.0, min(1.0, value * volume)) * 32767)
            raw.extend(struct.pack("<h", sample))
        buffer = io.BytesIO()
        with wave.open(buffer, "wb") as wav:
            wav.setnchannels(1)
            wav.setsampwidth(2)
            wav.setframerate(sample_rate)
            wav.writeframes(bytes(raw))
        buffer.seek(0)
        return pygame.mixer.Sound(file=buffer)

    SOUND_BANK = {
        "punch": make_sweep_sound(180, 65, 0.20, 0.55, 0.18),
        "kick": make_sweep_sound(240, 55, 0.27, 0.50, 0.22),
        "gatling": make_sweep_sound(330, 90, 0.42, 0.42, 0.30),
        "bazooka": make_sweep_sound(100, 35, 0.48, 0.62, 0.35),
        "jet": make_sweep_sound(520, 75, 0.32, 0.55, 0.20),
        "smoke": make_sweep_sound(420, 150, 0.35, 0.30, 0.40),
        "pepper": make_sweep_sound(650, 180, 0.22, 0.42, 0.15),
        "dash": make_sweep_sound(700, 240, 0.16, 0.28, 0.10),
    }
except Exception:
    # O jogo continua funcionando mesmo se o mixer nao estiver disponivel.
    SOUND_BANK = {}

try:
    from plyer import tts as android_tts
except Exception:
    android_tts = None

def play_game_sound(sound_name):
    sound = SOUND_BANK.get(sound_name)
    if sound is None and pygame.mixer.get_init():
        # Efeitos distintos por fruta, criados sob demanda para poupar memoria no celular.
        fruit = next((f for f in globals().get("FRUIT_CATALOG", []) if f["sound"] == sound_name), None)
        if fruit is not None:
            seed = sum(ord(ch) for ch in sound_name)
            start = 180 + (seed % 520)
            end = 45 + ((seed * 7) % 260)
            try:
                sound = make_sweep_sound(start, end, 0.28, 0.42, 0.22)
                SOUND_BANK[sound_name] = sound
            except Exception:
                sound = None
    if sound is not None:
        try:
            sound.play()
        except Exception:
            pass

def announce_move(text):
    # Mostra o nome do golpe e tenta falar usando a voz instalada no Android.
    add_float_text(player.x, player.y - 78, text.upper(), GOLD)
    if android_tts is not None:
        try:
            android_tts.speak(text)
        except Exception:
            pass

# Definicao das ilhas
ISLANDS = [
    {"name": "1. Vila Foosha", "x": 1800, "y": 1800, "r": 520, "npc_lv": 3, "color": (72, 175, 78)},
    {"name": "2. Shells Town", "x": 4860, "y": 1980, "r": 560, "npc_lv": 20, "color": (85, 170, 95)},
    {"name": "3. Vila Orange", "x": 8100, "y": 3240, "r": 580, "npc_lv": 80, "color": (210, 145, 65)},
    {"name": "4. Vila Syrup", "x": 7560, "y": 6660, "r": 600, "npc_lv": 180, "color": (95, 185, 90)},
    {"name": "5. Baratie", "x": 4320, "y": 7920, "r": 580, "npc_lv": 300, "color": (120, 165, 195)},
    {"name": "6. Arlong Park", "x": 1620, "y": 6840, "r": 620, "npc_lv": 600, "color": (65, 155, 145)},
    {"name": "7. Loguetown", "x": 4860, "y": 4860, "r": 680, "npc_lv": 1000, "color": (130, 140, 150)},
    {"name": "8. Ilha das Armas", "x": 10080, "y": 5400, "r": 500, "npc_lv": 1200, "color": (105, 125, 95)},
]

# Catalogo dos 3 Barcos em cada ilha
BOAT_CATALOG = [
    {"id": 1, "name": "Bote (1 Lugar)", "cap": 1, "cost": 10, "speed": 7.5, "w": 54, "h": 28, "color": (160, 105, 50)},
    {"id": 2, "name": "Caravela (5 Lugares)", "cap": 5, "cost": 20, "speed": 10.5, "w": 96, "h": 46, "color": (125, 75, 35)},
    {"id": 3, "name": "Navio Titanic", "cap": 50, "cost": 200, "speed": 14.5, "w": 210, "h": 88, "color": (35, 38, 48)},
]

# Skills do Personagem
SKILLS = [
    {"name": "Pistol", "req": 10, "cd": 1.2, "timer": 0.0, "dmg_mult": 2.0, "range": 240, "type": "punch"},
    {"name": "Stamp", "req": 20, "cd": 1.8, "timer": 0.0, "dmg_mult": 2.6, "range": 220, "type": "kick"},
    {"name": "Gatling", "req": 30, "cd": 2.8, "timer": 0.0, "dmg_mult": 3.4, "range": 210, "type": "gatling"},
    {"name": "Bazooka", "req": 50, "cd": 3.5, "timer": 0.0, "dmg_mult": 4.5, "range": 270, "type": "bazooka"},
    {"name": "Jet Pistol", "req": 60, "cd": 4.2, "timer": 0.0, "dmg_mult": 6.2, "range": 340, "type": "jet"},
]


# Frutas do catalogo: 20 comuns e 10 raras. Sons sintetizados localmente.
FRUIT_CATALOG = [
    {'id': 'gomu', 'name': 'Gomu Gomu no Mi', 'rarity': 'comum', 'cost': 5000, 'moves': ['Pistol', 'Gatling', 'Bazooka', 'Rocket', 'Axe'], 'mults': (2.0, 3.0, 4.0, 2.8, 4.5), 'sound': 'gomu'},
    {'id': 'bara', 'name': 'Bara Bara no Mi', 'rarity': 'comum', 'cost': 5500, 'moves': ['Bara Punch', 'Bara Festival', 'Bara Cannon', 'Bara Kick', 'Bara Slash'], 'mults': (2.0, 3.2, 4.0, 2.8, 4.6), 'sound': 'bara'},
    {'id': 'sube', 'name': 'Sube Sube no Mi', 'rarity': 'comum', 'cost': 5800, 'moves': ['Deslize', 'Escorregao', 'Giro Liso', 'Investida', 'Impacto Liso'], 'mults': (1.8, 2.8, 3.6, 3.0, 4.2), 'sound': 'sube'},
    {'id': 'bomu', 'name': 'Bomu Bomu no Mi', 'rarity': 'comum', 'cost': 6500, 'moves': ['Bomba', 'Explosao', 'Bomba de Ar', 'Chuva Explosiva', 'Mega Bomba'], 'mults': (2.5, 3.2, 4.0, 4.5, 5.2), 'sound': 'bomu'},
    {'id': 'kilo', 'name': 'Kilo Kilo no Mi', 'rarity': 'comum', 'cost': 6200, 'moves': ['Peso Leve', 'Peso Medio', 'Peso Pesado', 'Queda de Peso', 'Impacto Kilo'], 'mults': (1.8, 2.8, 3.8, 4.3, 5.0), 'sound': 'kilo'},
    {'id': 'doru', 'name': 'Doru Doru no Mi', 'rarity': 'comum', 'cost': 6800, 'moves': ['Parede de Cera', 'Lanca de Cera', 'Punho de Cera', 'Prisao', 'Martelo de Cera'], 'mults': (2.0, 3.0, 3.8, 4.2, 5.0), 'sound': 'doru'},
    {'id': 'bane', 'name': 'Bane Bane no Mi', 'rarity': 'comum', 'cost': 7000, 'moves': ['Mola Punch', 'Mola Kick', 'Salto Mola', 'Impacto Mola', 'Turbina'], 'mults': (2.0, 2.8, 3.5, 4.0, 4.8), 'sound': 'bane'},
    {'id': 'noro', 'name': 'Noro Noro no Mi', 'rarity': 'comum', 'cost': 7500, 'moves': ['Raio Lento', 'Onda Noro', 'Lento Duplo', 'Campo Lento', 'Explosao Noro'], 'mults': (2.0, 2.7, 3.4, 4.0, 4.8), 'sound': 'noro'},
    {'id': 'doa', 'name': 'Doa Doa no Mi', 'rarity': 'comum', 'cost': 7800, 'moves': ['Porta', 'Porta Aerea', 'Giro Dimensional', 'Passagem', 'Impacto Portal'], 'mults': (2.0, 3.0, 3.5, 4.2, 4.9), 'sound': 'doa'},
    {'id': 'awa', 'name': 'Awa Awa no Mi', 'rarity': 'comum', 'cost': 8200, 'moves': ['Bolhas', 'Sabao', 'Onda de Espuma', 'Prisao de Bolhas', 'Tsunami de Espuma'], 'mults': (2.0, 2.8, 3.6, 4.1, 5.0), 'sound': 'awa'},
    {'id': 'beri', 'name': 'Beri Beri no Mi', 'rarity': 'comum', 'cost': 8500, 'moves': ['Bola Beri', 'Chuva de Bolas', 'Escudo', 'Tiro Beri', 'Impacto Redondo'], 'mults': (2.0, 3.0, 3.5, 4.0, 4.8), 'sound': 'beri'},
    {'id': 'supa', 'name': 'Supa Supa no Mi', 'rarity': 'comum', 'cost': 9000, 'moves': ['Lamina', 'Corte Duplo', 'Laminas Giratorias', 'Corte Cruzado', 'Tempestade de Aco'], 'mults': (2.3, 3.0, 3.8, 4.5, 5.2), 'sound': 'supa'},
    {'id': 'toge', 'name': 'Toge Toge no Mi', 'rarity': 'comum', 'cost': 9500, 'moves': ['Espinhos', 'Espinho Duplo', 'Chuva de Espinhos', 'Giro Espinhoso', 'Explosao de Espinhos'], 'mults': (2.0, 3.0, 3.7, 4.2, 5.0), 'sound': 'toge'},
    {'id': 'hana', 'name': 'Hana Hana no Mi', 'rarity': 'comum', 'cost': 10000, 'moves': ['Clutch', 'Seis Flores', 'Onda de Bracos', 'Slap', 'Gigante'], 'mults': (2.2, 3.0, 3.8, 4.4, 5.2), 'sound': 'hana'},
    {'id': 'yomi', 'name': 'Yomi Yomi no Mi', 'rarity': 'comum', 'cost': 10500, 'moves': ['Corte Gelado', 'Alma Fria', 'Onda Fantasma', 'Nevoa da Alma', 'Corte da Alma'], 'mults': (2.2, 3.0, 3.8, 4.4, 5.2), 'sound': 'yomi'},
    {'id': 'moku', 'name': 'Moku Moku no Mi', 'rarity': 'comum', 'cost': 11000, 'moves': ['Punho de Fumaca', 'Jato de Fumaca', 'Prensar', 'Nuvem Branca', 'Tempestade de Fumaca'], 'mults': (2.2, 3.0, 3.8, 4.5, 5.3), 'sound': 'moku'},
    {'id': 'mera', 'name': 'Mera Mera no Mi', 'rarity': 'comum', 'cost': 12000, 'moves': ['Hiken', 'Hibashira', 'Enkai', 'Higan', 'Dai Enkai'], 'mults': (2.5, 3.5, 4.2, 4.8, 5.8), 'sound': 'mera'},
    {'id': 'goro', 'name': 'Goro Goro no Mi', 'rarity': 'comum', 'cost': 14000, 'moves': ['El Thor', 'Raigo', 'Kari', 'Sango', 'Amaru'], 'mults': (2.6, 3.7, 4.4, 5.0, 6.0), 'sound': 'goro'},
    {'id': 'suna', 'name': 'Suna Suna no Mi', 'rarity': 'comum', 'cost': 13000, 'moves': ['Deserto Spada', 'Areia Movedica', 'Sables', 'Areia Cortante', 'Deserto Grande'], 'mults': (2.5, 3.5, 4.2, 4.8, 5.8), 'sound': 'suna'},
    {'id': 'mane', 'name': 'Mane Mane no Mi', 'rarity': 'comum', 'cost': 12500, 'moves': ['Toque Copia', 'Clone', 'Troca de Rosto', 'Finta', 'Golpe Espelhado'], 'mults': (2.0, 2.8, 3.6, 4.2, 5.0), 'sound': 'mane'},
    {'id': 'pika', 'name': 'Pika Pika no Mi', 'rarity': 'rara', 'cost': 80000, 'moves': ['Yasakani no Magatama', 'Ama no Murakumo', 'Yata no Kagami', 'Velocidade da Luz', 'Kizaru Kick'], 'mults': (3.5, 4.5, 5.0, 5.8, 6.5), 'sound': 'pika'},
    {'id': 'hie', 'name': 'Hie Hie no Mi', 'rarity': 'rara', 'cost': 75000, 'moves': ['Ice Age', 'Ice Saber', 'Partisan', 'Ice Ball', 'Ice Time'], 'mults': (3.2, 4.2, 4.8, 5.5, 6.2), 'sound': 'hie'},
    {'id': 'magu', 'name': 'Magu Magu no Mi', 'rarity': 'rara', 'cost': 95000, 'moves': ['Ryusei Kazan', 'Dai Funka', 'Meigo', 'Inugami Guren', '流星火山'], 'mults': (3.8, 4.8, 5.4, 6.0, 7.0), 'sound': 'magu'},
    {'id': 'ope', 'name': 'Ope Ope no Mi', 'rarity': 'rara', 'cost': 110000, 'moves': ['ROOM', 'Takt', 'Amputate', 'Counter Shock', 'Gamma Knife'], 'mults': (3.2, 4.2, 5.0, 5.8, 6.8), 'sound': 'ope'},
    {'id': 'gura', 'name': 'Gura Gura no Mi', 'rarity': 'rara', 'cost': 125000, 'moves': ['Tremor', '震動', 'Gekishin', 'Quake Punch', 'Tsunami'], 'mults': (4.0, 5.0, 5.8, 6.5, 7.5), 'sound': 'gura'},
    {'id': 'ito', 'name': 'Ito Ito no Mi', 'rarity': 'rara', 'cost': 90000, 'moves': ['Parasite', 'Overheat', 'Birdcage', 'Black Knight', 'God Thread'], 'mults': (3.2, 4.2, 5.0, 5.8, 6.8), 'sound': 'ito'},
    {'id': 'mochi', 'name': 'Mochi Mochi no Mi', 'rarity': 'rara', 'cost': 105000, 'moves': ['Mochi Thrust', 'Kagami Mochi', 'Buzz Cut Mochi', 'Mochi Gattling', 'Kaku Mochi'], 'mults': (3.4, 4.4, 5.2, 6.0, 7.0), 'sound': 'mochi'},
    {'id': 'leopard', 'name': 'Neko Neko no Mi: Modelo Leopardo', 'rarity': 'rara', 'cost': 145000, 'moves': ['Shigan', 'Rankyaku', 'Rokuogan', 'Leopard Rush', 'Tempestade Leopardo'], 'mults': (3.5, 4.5, 5.3, 6.2, 7.2), 'sound': 'leopard'},
    {'id': 'seiryu', 'name': 'Uo Uo no Mi: Seiryu', 'rarity': 'rara', 'cost': 180000, 'moves': ['Boro Breath', 'Dragon Twister', 'Kongo Kabura', 'Flame Clouds', 'Blast Breath'], 'mults': (4.0, 5.0, 5.8, 6.8, 7.8), 'sound': 'seiryu'},
    {'id': 'nika', 'name': 'Nika (Hito Hito no Mi, Modelo Nika)', 'rarity': 'rara', 'cost': 250000, 'moves': ['Dawn Pistol', 'Dawn Rocket', 'Gigant', 'Bajrang Impact', 'Joyful Gatling'], 'mults': (4.5, 5.5, 6.5, 7.5, 8.5), 'sound': 'nika'},
]

# Catalogo unico de armas usado tanto na compra quanto na exibicao.
WEAPON_CATALOG = [
    {"id": "zoro", "name": "3 ESPADAS DO ZORO", "cost": 200},
    {"id": "mihawk", "name": "ESPADA DO MIHAWK", "cost": 100000},
    {"id": "usopp", "name": "ESTILINGUE DO USOPP", "cost": 100},
]

class Player:
    def __init__(self):
        self.x = 1800.0
        self.y = 1800.0
        self.level = 6
        self.kills = 0
        self.money = 15000  # saldo inicial para testar as lojas e comprar itens basicos
        self.max_hp = 220
        self.hp = 220
        self.atk = 24
        self.facing_x = 1.0
        self.facing_y = 0.0
        self.in_water = False
        self.anim_timer = 0.0
        self.attack_anim = 0.0
        self.attack_max = 0.25
        self.attack_type = None
        self.attack_range = 130
        self.hurt_flash = 0.0
        self.walk_cycle = 0.0
        self.owned_boats = []
        self.active_boat = None
        self.boarded = False
        self.faction = "pirate"
        # Variaveis do Dash (Impulso rapido com toque duplo)
        self.dash_timer = 0.0
        self.dash_cd = 0.0
        self.dash_vx = 0.0
        self.dash_vy = 0.0
        self.owned_weapons = []
        self.weapon = "normal"
        self.fruit = None
        self.fruit_inventory = []
        self.stored_fruits = []
        self.selected_inventory_fruit = None
        self.fruit_cooldowns = [0.0] * 5
        self.usopp_cooldowns = {"smoke": 0.0, "pepper": 0.0}

    def gain_kill(self):
        self.kills += 1
        if self.kills % 3 == 0:
            self.money += 250 + self.level * 10
        if self.kills <= 10:
            self.level += 2
        elif self.kills <= 30:
            self.level += 8
        elif self.kills <= 60:
            self.level += 18
        else:
            self.level += 35
        self.max_hp = 150 + self.level * 16
        self.hp = min(self.max_hp, self.hp + int(self.max_hp * 0.35))
        self.atk = 15 + int(self.level * 2.4)

class PirateNPC:
    def __init__(self, island_idx):
        self.island_idx = island_idx
        self.spawn()

    def spawn(self):
        isl = ISLANDS[self.island_idx]
        ang = random.uniform(0, math.pi * 2)
        dist = random.uniform(70, isl["r"] - 95)
        self.x = isl["x"] + math.cos(ang) * dist
        self.y = isl["y"] + math.sin(ang) * dist
        self.level = isl["npc_lv"]
        self.max_hp = 50 + self.level * 12
        self.hp = self.max_hp
        self.atk = 6 + int(self.level * 1.5)
        self.alive = True
        self.respawn_timer = 0.0
        self.atk_cd = random.uniform(0.6, 1.4)
        self.hit_flash = 0.0
        self.punch_anim = 0.0
        self.facing_x = -1.0
        self.facing_y = 0.0
        self.confused_timer = 0.0

DOCKS = []
for idx, isl in enumerate(ISLANDS):
    dock_x = isl["x"] + int(isl["r"] * 0.72)
    dock_y = isl["y"] + int(isl["r"] * 0.55)
    DOCKS.append({"island_idx": idx, "x": dock_x, "y": dock_y})

npcs = []
for idx in range(len(ISLANDS) - 1):
    for _ in range(5):
        npcs.append(PirateNPC(idx))

floating_texts = []
def add_float_text(x, y, text, color=WHITE):
    if len(floating_texts) >= 18:
        floating_texts.pop(0)
    floating_texts.append([x, y, text, color, 0.85])

player = Player()
game_state = "select_faction"

# Estado de controles multitoque e toque duplo
active_touches = {}
joy_touch_id = None
joy_vec = [0.0, 0.0]
dpad_state = {"up": False, "down": False, "left": False, "right": False}
last_tap_time = {"up": 0.0, "down": 0.0, "left": 0.0, "right": 0.0}
shop_open = False
shop_mode = "boats"
fruit_shop_page = 0
fruit_inventory_page = 0

def trigger_dash(direction):
    if player.dash_cd > 0 or player.dash_timer > 0 or player.boarded:
        return
    dirs = {
        "up": (0.0, -1.0),
        "down": (0.0, 1.0),
        "left": (-1.0, 0.0),
        "right": (1.0, 0.0),
    }
    dx, dy = dirs[direction]
    player.dash_vx = dx
    player.dash_vy = dy
    player.facing_x = dx
    player.facing_y = dy
    player.dash_timer = 0.14   # Duracao curta (impulso perto)
    player.dash_cd = 0.75      # Recarga rapida
    add_float_text(player.x, player.y - 38, "SORU!", (160, 235, 255))
    play_game_sound("dash")

def get_selection_rects(w, h):
    portrait = h > w
    if portrait:
        card_w = min(w - 48, 340)
        card_h = min(int(h * 0.30), 210)
        marine_rect = pygame.Rect((w - card_w) // 2, int(h * 0.24), card_w, card_h)
        pirate_rect = pygame.Rect((w - card_w) // 2, int(h * 0.58), card_w, card_h)
    else:
        card_w = min(int(w * 0.38), 320)
        card_h = min(int(h * 0.54), 260)
        gap = int(w * 0.06)
        total_w = card_w * 2 + gap
        start_x = (w - total_w) // 2
        top_y = int(h * 0.27)
        marine_rect = pygame.Rect(start_x, top_y, card_w, card_h)
        pirate_rect = pygame.Rect(start_x + card_w + gap, top_y, card_w, card_h)
    return marine_rect, pirate_rect

def get_ui_layout(w, h):
    portrait = h > w
    joy_r = int(min(w, h) * (0.10 if portrait else 0.115))
    joy_cx = int(w * (0.18 if portrait else 0.13))
    joy_cy = int(h * (0.56 if portrait else 0.50))

    btn_s = int(min(w, h) * (0.088 if portrait else 0.095))
    gap = int(btn_s * 0.38)
    base_x = joy_cx
    base_y = int(h * (0.81 if portrait else 0.80))

    dpad = {
        "up":    pygame.Rect(base_x - btn_s // 2, base_y - btn_s - gap, btn_s, btn_s),
        "down":  pygame.Rect(base_x - btn_s // 2, base_y + gap, btn_s, btn_s),
        "left":  pygame.Rect(base_x - btn_s - gap - btn_s // 2, base_y - btn_s // 2, btn_s, btn_s),
        "right": pygame.Rect(base_x + gap + btn_s // 2, base_y - btn_s // 2, btn_s, btn_s),
    }

    atk_r = int(min(w, h) * (0.085 if portrait else 0.095))
    atk_cx = int(w * (0.84 if portrait else 0.88))
    atk_cy = int(h * (0.76 if portrait else 0.72))

    skill_r = int(min(w, h) * (0.056 if portrait else 0.064))
    skill_btns = []
    angles = [165, 138, 110, 82, 54] if portrait else [175, 148, 120, 92, 64]
    arc_dist = atk_r + skill_r + int(min(w, h) * 0.045)
    for i, deg in enumerate(angles):
        rad = math.radians(deg)
        sx = int(atk_cx + math.cos(rad) * arc_dist)
        sy = int(atk_cy - math.sin(rad) * arc_dist)
        skill_btns.append((i, sx, sy, skill_r))

    # Lojas em cantos diferentes para nao ficarem empilhadas no mesmo lugar.
    shop_btn_w = min(190, max(142, int(w * 0.34)))
    shop_btn_h = 48
    shop_x = 14
    boat_y = 106 if portrait else 96
    board_y = boat_y + 54
    boat_btn = pygame.Rect(shop_x, boat_y, shop_btn_w, shop_btn_h)
    board_btn = pygame.Rect(shop_x, board_y, shop_btn_w, shop_btn_h)
    right_x = w - shop_btn_w - 14
    weapon_btn = pygame.Rect(right_x, 106 if portrait else 96, shop_btn_w, shop_btn_h)
    fruit_btn = pygame.Rect(right_x, (106 if portrait else 96) + 54, shop_btn_w, shop_btn_h)
    inventory_btn = pygame.Rect(right_x, (106 if portrait else 96) + 108, shop_btn_w, shop_btn_h)

    modal_w = min(w - 24, 560)
    modal_h = min(h - 24, 560)
    modal_rect = pygame.Rect((w - modal_w) // 2, (h - modal_h) // 2, modal_w, modal_h)
    close_rect = pygame.Rect(modal_rect.right - 46, modal_rect.top + 8, 38, 38)
    shop_items = []
    item_count = 6 if shop_mode in ("fruits", "inventory") else len(WEAPON_CATALOG) if shop_mode == "weapons" else len(BOAT_CATALOG)
    bottom_space = 92 if shop_mode in ("fruits", "inventory") else 18
    available_h = max(120, modal_h - 70 - bottom_space)
    row_gap = 7
    row_h = max(38, min(68, (available_h - row_gap * max(0, item_count - 1)) // max(1, item_count)))
    for i in range(item_count):
        ir = pygame.Rect(modal_rect.x + 12, modal_rect.y + 54 + i * (row_h + row_gap), modal_w - 24, row_h)
        shop_items.append((i, ir))
    fruit_prev = pygame.Rect(modal_rect.x + 16, modal_rect.bottom - 42, 92, 30)
    fruit_next = pygame.Rect(modal_rect.right - 108, modal_rect.bottom - 42, 92, 30)

    return {
        "portrait": portrait,
        "joy_cx": joy_cx, "joy_cy": joy_cy, "joy_r": joy_r,
        "dpad": dpad,
        "atk_cx": atk_cx, "atk_cy": atk_cy, "atk_r": atk_r,
        "skill_btns": skill_btns,
        "boat_btn": boat_btn,
        "board_btn": board_btn,
        "weapon_btn": weapon_btn,
        "fruit_btn": fruit_btn,
        "inventory_btn": inventory_btn,
        "modal_rect": modal_rect,
        "close_rect": close_rect,
        "shop_items": shop_items,
        "fruit_prev": fruit_prev,
        "fruit_next": fruit_next,
    }

def check_in_water(x, y):
    for isl in ISLANDS:
        if math.hypot(x - isl["x"], y - isl["y"]) <= isl["r"]:
            return False
    return True

def perform_attack(skill_idx=None):
    if player.attack_anim > 0:
        return
    if skill_idx is None:
        player.attack_type = "basic"
        player.attack_max = 0.22
        player.attack_anim = 0.22
        player.attack_range = 135
        dmg = player.atk
        if player.weapon == "zoro":
            dmg = int(dmg * 1.8)
        elif player.weapon == "mihawk":
            dmg = int(dmg * 4.0)
    else:
        if player.fruit is not None:
            if player.fruit_cooldowns[skill_idx] > 0:
                return
            player.fruit_cooldowns[skill_idx] = 2.0 + skill_idx * 0.45
            move_name = player.fruit["moves"][skill_idx]
            mult = player.fruit["mults"][skill_idx]
            player.attack_type = "gatling" if skill_idx == 1 else ("bazooka" if skill_idx in (2, 4) else "punch")
            player.attack_max = 0.42 if skill_idx in (1, 4) else 0.34
            player.attack_anim = player.attack_max
            player.attack_range = 220 + skill_idx * 22
            dmg = int(player.atk * mult)
            announce_move(f"{player.fruit['name']}: {move_name}!")
            play_game_sound(player.fruit["sound"])
        else:
            if player.faction == "marine":
                return
            sk = SKILLS[skill_idx]
            if player.kills < sk["req"] or sk["timer"] > 0:
                return
            sk["timer"] = sk["cd"]
            player.attack_type = sk["type"]
            player.attack_max = 0.34 if sk["type"] != "gatling" else 0.45
            player.attack_anim = player.attack_max
            player.attack_range = sk["range"]
            dmg = int(player.atk * sk["dmg_mult"])
            move_names = ["Gomu Gomu no Pistol!", "Gomu Gomu no Stamp!", "Gomu Gomu no Gatling!", "Gomu Gomu no Bazooka!", "Gomu Gomu no Jet Pistol!"]
            announce_move(move_names[skill_idx])
            play_game_sound(sk["type"])

    # Soco simples nao concede elasticidade aos marinheiros.
    if skill_idx is None:
        if player.faction == "marine":
            announce_move("Soco da Marinha!")
        else:
            announce_move("Gomu Gomu no Pistol!")
        play_game_sound("punch")

    fx, fy = player.facing_x, player.facing_y
    rng = player.attack_range
    hit_any = False
    for npc in npcs:
        if not npc.alive:
            continue
        dx = npc.x - player.x
        dy = npc.y - player.y
        if abs(dx) > rng + 60 or abs(dy) > rng + 60:
            continue
        dist = math.hypot(dx, dy)
        if dist <= rng + 32:
            dot = (dx / dist) * fx + (dy / dist) * fy if dist > 1 else 1.0
            if dot > 0.25 or dist < 55:
                final_dmg = dmg + random.randint(-2, 4)
                npc.hp -= final_dmg
                npc.hit_flash = 0.14
                npc.x += fx * (28 if player.attack_type == "bazooka" else 12)
                npc.y += fy * (28 if player.attack_type == "bazooka" else 12)
                add_float_text(npc.x, npc.y - 35, f"-{final_dmg}", GOLD if skill_idx is not None else WHITE)
                hit_any = True
                if npc.hp <= 0:
                    npc.alive = False
                    npc.respawn_timer = 3.5
                    old_kills = player.kills
                    player.gain_kill()
                    add_float_text(npc.x, npc.y - 55, f"LV.{player.level}!", (100, 255, 130))
                    if player.kills % 3 == 0 and player.kills > old_kills:
                        add_float_text(player.x, player.y - 65, "+10 R$", GOLD)
    if hit_any:
        player.walk_cycle += 0.2

def perform_usopp_skill(skill):
    if player.weapon != "usopp":
        return
    if player.usopp_cooldowns[skill] > 0:
        return
    if skill == "smoke":
        player.usopp_cooldowns["smoke"] = 7.0
        affected = 0
        for npc in npcs:
            if npc.alive and math.hypot(npc.x - player.x, npc.y - player.y) <= 330:
                npc.confused_timer = 4.0
                affected += 1
        announce_move("Bala de Fumaca!")
        play_game_sound("smoke")
        add_float_text(player.x, player.y - 55, f"FUMACA! {affected} NPCs", (210, 220, 230))
    elif skill == "pepper":
        player.usopp_cooldowns["pepper"] = 1.8
        fx, fy = player.facing_x, player.facing_y
        hit = 0
        for npc in npcs:
            if not npc.alive:
                continue
            dx, dy = npc.x - player.x, npc.y - player.y
            dist = math.hypot(dx, dy)
            if dist <= 360 and dist > 0:
                dot = (dx / dist) * fx + (dy / dist) * fy
                if dot > 0.35:
                    damage = max(12, int(player.atk * 1.35))
                    npc.hp -= damage
                    npc.hit_flash = 0.18
                    add_float_text(npc.x, npc.y - 35, f"-{damage} PIMENTA", GOLD)
                    hit += 1
                    if npc.hp <= 0:
                        npc.alive = False
                        npc.respawn_timer = 3.5
                        old_kills = player.kills
                        player.gain_kill()
                        if player.kills % 3 == 0 and player.kills > old_kills:
                            add_float_text(player.x, player.y - 65, "+10 R$", GOLD)
        announce_move("Bala de Pimenta!")
        play_game_sound("pepper")
        add_float_text(player.x, player.y - 55, "BALA DE PIMENTA!", (255, 170, 60))

def handle_pointer_down(tid, px, py, ui):
    global joy_touch_id, shop_open, shop_mode, game_state, fruit_shop_page, fruit_inventory_page
    active_touches[tid] = (px, py)

    if game_state == "select_faction":
        marine_rect, pirate_rect = get_selection_rects(W, H)
        if marine_rect.collidepoint(px, py):
            player.faction = "marine"
            player.fruit = None
            player.weapon = "normal"
            game_state = "playing"
            add_float_text(player.x, player.y - 50, "Marinheiro!", (150, 210, 255))
        elif pirate_rect.collidepoint(px, py):
            player.faction = "pirate"
            player.fruit = FRUIT_CATALOG[0]
            game_state = "playing"
            add_float_text(player.x, player.y - 50, "Pirata!", GOLD)
        return

    if shop_open:
        if ui["close_rect"].collidepoint(px, py) or not ui["modal_rect"].collidepoint(px, py):
            shop_open = False
            return
        if shop_mode in ("fruits", "inventory"):
            if ui["fruit_prev"].collidepoint(px, py):
                if shop_mode == "fruits":
                    fruit_shop_page = max(0, fruit_shop_page - 1)
                else:
                    fruit_inventory_page = max(0, fruit_inventory_page - 1)
                return
            if ui["fruit_next"].collidepoint(px, py):
                if shop_mode == "fruits":
                    fruit_shop_page = min(max(0, (len(FRUIT_CATALOG) - 1) // 6), fruit_shop_page + 1)
                else:
                    fruit_inventory_page = min(max(0, (len(player.fruit_inventory) - 1) // 6), fruit_inventory_page + 1)
                return
            if shop_mode == "inventory":
                # Os botoes Guardar/Comer ficam na faixa inferior do painel.
                save_rect = pygame.Rect(ui["modal_rect"].x + 112, ui["modal_rect"].bottom - 78, 112, 32)
                eat_rect = pygame.Rect(ui["modal_rect"].right - 224, ui["modal_rect"].bottom - 78, 112, 32)
                if save_rect.collidepoint(px, py) and player.selected_inventory_fruit is not None:
                    selected = player.selected_inventory_fruit
                    if selected not in player.stored_fruits:
                        player.stored_fruits.append(selected)
                    add_float_text(player.x, player.y - 50, "FRUTA GUARDADA!", (140, 220, 255))
                    player.selected_inventory_fruit = None
                    return
                if eat_rect.collidepoint(px, py) and player.selected_inventory_fruit is not None:
                    fruit = next((f for f in player.fruit_inventory if f["id"] == player.selected_inventory_fruit), None)
                    if fruit is not None:
                        player.fruit = fruit
                        player.fruit_cooldowns = [0.0] * 5
                        player.weapon = "normal"
                        if player.selected_inventory_fruit in player.stored_fruits:
                            player.stored_fruits.remove(player.selected_inventory_fruit)
                        announce_move(f"Comi a {fruit['name']}!")
                        add_float_text(player.x, player.y - 50, f"{fruit['name']} EQUIPADA!", GOLD)
                    player.selected_inventory_fruit = None
                    return
        for idx, ir in ui["shop_items"]:
            # Area de toque ampliada para facilitar a compra no Android.
            if ir.inflate(24, 18).collidepoint(px, py):
                if shop_mode == "fruits":
                    fruit_idx = fruit_shop_page * 6 + idx
                    if fruit_idx < len(FRUIT_CATALOG):
                        fruit = FRUIT_CATALOG[fruit_idx]
                        already_owned = any(f["id"] == fruit["id"] for f in player.fruit_inventory)
                        if already_owned or (player.fruit and player.fruit["id"] == fruit["id"]):
                            add_float_text(player.x, player.y - 50, "VOCE JA TEM ESSA FRUTA!", GOLD)
                        elif player.money >= fruit["cost"]:
                            player.money -= fruit["cost"]
                            player.fruit_inventory.append(fruit)
                            add_float_text(player.x, player.y - 50, f"{fruit['name']} NA MOCHILA!", GOLD)
                        else:
                            add_float_text(player.x, player.y - 50, "DINHEIRO INSUFICIENTE!", RED)
                    return
                if shop_mode == "inventory":
                    inv_idx = fruit_inventory_page * 6 + idx
                    if inv_idx < len(player.fruit_inventory):
                        player.selected_inventory_fruit = player.fruit_inventory[inv_idx]["id"]
                        add_float_text(player.x, player.y - 50, "FRUTA SELECIONADA", (160, 220, 255))
                    return
                if shop_mode == "boats":
                    if not (0 <= idx < len(BOAT_CATALOG)):
                        add_float_text(player.x, player.y - 50, "BARCO INDISPONIVEL!", RED)
                        return
                    boat = BOAT_CATALOG[idx]
                    if boat["id"] in player.owned_boats:
                        player.active_boat = boat
                        add_float_text(player.x, player.y - 50, f"{boat['name']} equipado!", (120, 220, 255))
                    elif player.money >= boat["cost"]:
                        player.money -= boat["cost"]
                        player.owned_boats.append(boat["id"])
                        player.active_boat = boat
                        add_float_text(player.x, player.y - 50, f"Comprou {boat['name']}!", GOLD)
                    else:
                        add_float_text(player.x, player.y - 50, "Dinheiro insuficiente!", RED)
                elif shop_mode == "weapons":
                    # Protecao contra indices antigos ou fora da lista.
                    if not (0 <= idx < len(WEAPON_CATALOG)):
                        add_float_text(player.x, player.y - 50, "ITEM INDISPONIVEL!", RED)
                        return
                    weapon = WEAPON_CATALOG[idx]
                    if weapon["id"] in player.owned_weapons:
                        player.weapon = weapon["id"]
                        add_float_text(player.x, player.y - 50, f"{weapon['name']} equipado!", GOLD)
                    elif player.money >= weapon["cost"]:
                        player.money -= weapon["cost"]
                        player.owned_weapons.append(weapon["id"])
                        player.weapon = weapon["id"]
                        add_float_text(player.x, player.y - 50, f"Comprou {weapon['name']}!", GOLD)
                    else:
                        add_float_text(player.x, player.y - 50, "Dinheiro insuficiente!", RED)
                return
        return

    if ui["boat_btn"].inflate(24, 18).collidepoint(px, py):
        shop_mode = "boats"
        shop_open = True
        return

    weapon_island = ISLANDS[7]
    near_weapon_shop = math.hypot(player.x - weapon_island["x"], player.y - weapon_island["y"]) < 210
    if near_weapon_shop and ui["weapon_btn"].inflate(28, 20).collidepoint(px, py):
        shop_mode = "weapons"
        shop_open = True
        return
    fruit_vendor_x = ISLANDS[7]["x"] + 145
    fruit_vendor_y = ISLANDS[7]["y"] + 35
    near_fruit_vendor = math.hypot(player.x - fruit_vendor_x, player.y - fruit_vendor_y) < 230
    if near_fruit_vendor and ui["fruit_btn"].inflate(28, 20).collidepoint(px, py):
        shop_mode = "fruits"
        fruit_shop_page = 0
        shop_open = True
        return
    if ui["inventory_btn"].inflate(24, 18).collidepoint(px, py):
        shop_mode = "inventory"
        fruit_inventory_page = 0
        player.selected_inventory_fruit = None
        shop_open = True
        return

    if player.active_boat is not None and ui["board_btn"].collidepoint(px, py):
        player.boarded = not player.boarded
        status = "Navegando!" if player.boarded else "Desembarcou!"
        add_float_text(player.x, player.y - 45, status, (130, 230, 255))
        return

    if math.hypot(px - ui["joy_cx"], py - ui["joy_cy"]) <= ui["joy_r"] * 1.35:
        joy_touch_id = tid
        update_joystick(px, py, ui)
        return

    # 4 Botoes direcionais com deteccao de toque duplo para impulso
    now = pygame.time.get_ticks() / 1000.0
    for direction, rect in ui["dpad"].items():
        if rect.inflate(14, 14).collidepoint(px, py):
            if now - last_tap_time[direction] <= 0.28:
                trigger_dash(direction)
                last_tap_time[direction] = 0.0
            else:
                last_tap_time[direction] = now
            dpad_state[direction] = True
            return

    if math.hypot(px - ui["atk_cx"], py - ui["atk_cy"]) <= ui["atk_r"] * 1.25:
        perform_attack(None)
        return

    for idx, sx, sy, sr in ui["skill_btns"]:
        if math.hypot(px - sx, py - sy) <= sr * 1.25:
            if player.weapon == "usopp" and idx == 0:
                perform_usopp_skill("smoke")
            elif player.weapon == "usopp" and idx == 1:
                perform_usopp_skill("pepper")
            else:
                perform_attack(idx)
            return

def update_joystick(px, py, ui):
    dx = px - ui["joy_cx"]
    dy = py - ui["joy_cy"]
    dist = math.hypot(dx, dy)
    max_r = ui["joy_r"]
    if dist > 6:
        clamped = min(dist, max_r)
        joy_vec[0] = (dx / dist) * (clamped / max_r)
        joy_vec[1] = (dy / dist) * (clamped / max_r)
    else:
        joy_vec[0] = 0.0
        joy_vec[1] = 0.0

def handle_pointer_up(tid, ui):
    global joy_touch_id
    if tid in active_touches:
        del active_touches[tid]
    if tid == joy_touch_id:
        joy_touch_id = None
        joy_vec[0] = 0.0
        joy_vec[1] = 0.0
    for k in dpad_state:
        dpad_state[k] = False
    for _, (tx, ty) in active_touches.items():
        for direction, rect in ui["dpad"].items():
            if rect.inflate(14, 14).collidepoint(tx, ty):
                dpad_state[direction] = True

def draw_boat(surf, bx, by, fx, fy, boat, bob):
    ang = math.atan2(fy, fx)
    bw, bh = boat["w"], boat["h"]
    boat_surf = pygame.Surface((bw + 40, bh + 40), pygame.SRCALPHA)
    cx, cy = (bw + 40) // 2, (bh + 40) // 2

    if boat["id"] == 1:
        pts = [(cx - bw//2, cy - bh//2), (cx + bw//3, cy - bh//2), (cx + bw//2, cy),
               (cx + bw//3, cy + bh//2), (cx - bw//2, cy + bh//2)]
        pygame.draw.polygon(boat_surf, boat["color"], pts)
        pygame.draw.polygon(boat_surf, WOOD_DARK, pts, 3)
        pygame.draw.line(boat_surf, WOOD_DARK, (cx - 6, cy - bh//2 + 3), (cx - 6, cy + bh//2 - 3), 3)
    elif boat["id"] == 2:
        pts = [(cx - bw//2, cy - bh//2), (cx + bw//4, cy - bh//2), (cx + bw//2, cy),
               (cx + bw//4, cy + bh//2), (cx - bw//2, cy + bh//2)]
        pygame.draw.polygon(boat_surf, boat["color"], pts)
        pygame.draw.polygon(boat_surf, WOOD_DARK, pts, 4)
        for offset in (-22, -4, 14):
            pygame.draw.line(boat_surf, WOOD_DARK, (cx + offset, cy - bh//2 + 5), (cx + offset, cy + bh//2 - 5), 3)
        pygame.draw.ellipse(boat_surf, WHITE, (cx - 10, cy - bh//2 - 6, 26, bh + 12))
        pygame.draw.ellipse(boat_surf, BLACK, (cx - 10, cy - bh//2 - 6, 26, bh + 12), 2)
    else:
        pts = [(cx - bw//2, cy - bh//2), (cx + bw//3, cy - bh//2), (cx + bw//2, cy),
               (cx + bw//3, cy + bh//2), (cx - bw//2, cy + bh//2)]
        pygame.draw.polygon(boat_surf, (25, 28, 36), pts)
        pygame.draw.polygon(boat_surf, RED, pts, 4)
        deck_rect = pygame.Rect(cx - bw//2 + 16, cy - bh//2 + 12, int(bw * 0.72), bh - 24)
        pygame.draw.rect(boat_surf, (235, 235, 240), deck_rect, border_radius=8)
        for i in range(4):
            fx_pos = cx - 55 + i * 36
            pygame.draw.circle(boat_surf, (215, 130, 45), (fx_pos, cy), 11)
            pygame.draw.circle(boat_surf, BLACK, (fx_pos, cy), 11, 2)
            pygame.draw.circle(boat_surf, (40, 40, 45), (fx_pos, cy), 5)

    rot = pygame.transform.rotate(boat_surf, -math.degrees(ang))
    rect = rot.get_rect(center=(int(bx), int(by + bob)))
    surf.blit(rot, rect)

def draw_character_outfit(surf, sx, sy, bob, walk_cycle, faction, in_water=False, boarded=False):
    if not in_water or boarded:
        leg_off = math.sin(walk_cycle) * 5
        if faction == "marine":
            pygame.draw.rect(surf, MARINE_WHITE, (int(sx - 11), int(sy + 4 + bob), 22, 12), border_radius=3)
            pygame.draw.rect(surf, BLACK, (int(sx - 11), int(sy + 4 + bob), 22, 12), 1, border_radius=3)
            pygame.draw.line(surf, MARINE_WHITE, (int(sx - 6), int(sy + 14 + bob)), (int(sx - 6), int(sy + 23 + leg_off)), 6)
            pygame.draw.line(surf, MARINE_WHITE, (int(sx + 6), int(sy + 14 + bob)), (int(sx + 6), int(sy + 23 - leg_off)), 6)
            pygame.draw.circle(surf, BLACK, (int(sx - 6), int(sy + 24 + leg_off)), 3)
            pygame.draw.circle(surf, BLACK, (int(sx + 6), int(sy + 24 - leg_off)), 3)
        else:
            pygame.draw.rect(surf, BLUE_SHORTS, (int(sx - 11), int(sy + 4 + bob), 22, 12), border_radius=3)
            pygame.draw.line(surf, SKIN, (int(sx - 6), int(sy + 14 + bob)), (int(sx - 6), int(sy + 23 + leg_off)), 5)
            pygame.draw.line(surf, SKIN, (int(sx + 6), int(sy + 14 + bob)), (int(sx + 6), int(sy + 23 - leg_off)), 5)

    if faction == "marine":
        pygame.draw.circle(surf, MARINE_WHITE, (int(sx), int(sy - 2 + bob)), 14)
        pygame.draw.circle(surf, BLACK, (int(sx), int(sy - 2 + bob)), 14, 2)
        pygame.draw.polygon(surf, MARINE_BLUE, [
            (int(sx - 7), int(sy - 7 + bob)),
            (int(sx + 7), int(sy - 7 + bob)),
            (int(sx), int(sy + 2 + bob))
        ])
        pygame.draw.circle(surf, SKIN, (int(sx), int(sy - 14 + bob)), 11)
        pygame.draw.rect(surf, MARINE_WHITE, (int(sx - 12), int(sy - 27 + bob), 24, 9), border_radius=3)
        pygame.draw.rect(surf, BLACK, (int(sx - 12), int(sy - 27 + bob), 24, 9), 1, border_radius=3)
        pygame.draw.rect(surf, MARINE_BLUE, (int(sx - 14), int(sy - 20 + bob), 28, 4), border_radius=2)
    else:
        pygame.draw.circle(surf, RED, (int(sx), int(sy - 2 + bob)), 14)
        pygame.draw.circle(surf, SKIN, (int(sx), int(sy - 14 + bob)), 11)
        pygame.draw.ellipse(surf, GOLD, (int(sx - 18), int(sy - 24 + bob), 36, 11))
        pygame.draw.ellipse(surf, RED, (int(sx - 11), int(sy - 23 + bob), 22, 6))
        pygame.draw.ellipse(surf, BLACK, (int(sx - 18), int(sy - 24 + bob), 36, 11), 2)

def draw_luffy(surf, sx, sy, dt):
    player.anim_timer += dt
    bob = math.sin(player.anim_timer * 7) * 3

    # Rastro visual do Dash (Soru)
    if player.dash_timer > 0:
        for i in range(1, 4):
            tx = int(sx - player.dash_vx * i * 16)
            ty = int(sy - player.dash_vy * i * 16)
            pygame.draw.circle(surf, (200, 240, 255), (tx, ty), 15 - i * 3, 2)

    if player.boarded and player.active_boat is not None:
        draw_boat(surf, sx, sy + 8, player.facing_x, player.facing_y, player.active_boat, bob * 0.7)

    if player.in_water and not player.boarded:
        r_wave = 24 + int(math.sin(player.anim_timer * 8) * 4)
        pygame.draw.circle(surf, (180, 235, 255), (int(sx), int(sy + 8)), r_wave, 2)

    if player.attack_anim > 0:
        prog = 1.0 - (player.attack_anim / player.attack_max)
        stretch = math.sin(prog * math.pi) * player.attack_range
        fx, fy = player.facing_x, player.facing_y
        px, py = -fy, fx
        sleeve_col = MARINE_WHITE if player.faction == "marine" else SKIN

        if player.attack_type in ("basic", "punch", "jet"):
            if player.faction == "marine" and player.attack_type == "basic":
                stretch *= 0.18
            arm_col = HAKI_BLACK if player.attack_type == "jet" else sleeve_col
            fist_col = HAKI_RED if player.attack_type == "jet" else SKIN
            w_arm = 11 if player.attack_type == "jet" else 8
            ex = sx + fx * (22 + stretch)
            ey = sy + fy * (22 + stretch)
            pygame.draw.line(surf, arm_col, (int(sx), int(sy)), (int(ex), int(ey)), w_arm)
            pygame.draw.circle(surf, fist_col, (int(ex), int(ey)), 14 if player.attack_type == "jet" else 11)
            pygame.draw.circle(surf, BLACK, (int(ex), int(ey)), 14 if player.attack_type == "jet" else 11, 2)
        elif player.attack_type == "kick":
            leg_col = MARINE_WHITE if player.faction == "marine" else SKIN
            shoe_col = BLACK if player.faction == "marine" else (165, 110, 60)
            ex = sx + fx * (24 + stretch)
            ey = sy + fy * (24 + stretch)
            pygame.draw.line(surf, leg_col, (int(sx), int(sy + 6)), (int(ex), int(ey + 6)), 10)
            pygame.draw.ellipse(surf, shoe_col, (int(ex - 14), int(ey - 8), 28, 22))
            pygame.draw.ellipse(surf, BLACK, (int(ex - 14), int(ey - 8), 28, 22), 2)
        elif player.attack_type == "gatling":
            for i in range(5):
                off = (i - 2) * 14
                st = stretch * (0.65 + 0.35 * math.sin(prog * 18 + i))
                ex = sx + fx * (25 + st) + px * off
                ey = sy + fy * (25 + st) + py * off
                pygame.draw.line(surf, sleeve_col, (int(sx + px * off * 0.4), int(sy + py * off * 0.4)), (int(ex), int(ey)), 6)
                pygame.draw.circle(surf, SKIN, (int(ex), int(ey)), 9)
                pygame.draw.circle(surf, BLACK, (int(ex), int(ey)), 9, 2)
        elif player.attack_type == "bazooka":
            for side in (-12, 12):
                ex = sx + fx * (26 + stretch) + px * side
                ey = sy + fy * (26 + stretch) + py * side
                pygame.draw.line(surf, sleeve_col, (int(sx + px * side), int(sy + py * side)), (int(ex), int(ey)), 9)
                pygame.draw.circle(surf, SKIN, (int(ex), int(ey)), 13)
                pygame.draw.circle(surf, BLACK, (int(ex), int(ey)), 13, 2)

    draw_character_outfit(surf, sx, sy, bob, player.walk_cycle, player.faction, player.in_water, player.boarded)

    # Armas equipadas visiveis no personagem
    if player.weapon in ("zoro", "mihawk"):
        fx, fy = player.facing_x, player.facing_y
        px, py = -fy, fx
        if player.weapon == "zoro":
            for offset in (-13, 0, 13):
                start = (int(sx + px * offset), int(sy + 4 + py * offset))
                end = (int(sx + fx * 30 + px * offset), int(sy + 4 + fy * 30 + py * offset))
                pygame.draw.line(surf, (205, 215, 225), start, end, 4)
                pygame.draw.line(surf, GOLD, (int(start[0] - px * 4), int(start[1] - py * 4)), start, 3)
        else:
            start = (int(sx + px * 12), int(sy - 2 + py * 12))
            end = (int(sx + fx * 48 + px * 12), int(sy - 2 + fy * 48 + py * 12))
            pygame.draw.line(surf, (225, 230, 240), start, end, 6)
            pygame.draw.line(surf, RED, (int(start[0] - px * 6), int(start[1] - py * 6)), start, 5)
    elif player.weapon == "usopp":
        pygame.draw.arc(surf, WOOD_DARK, (int(sx + 8), int(sy - 15), 22, 28), -1.2, 1.2, 4)
        pygame.draw.line(surf, (225, 225, 210), (int(sx + 18), int(sy - 14)), (int(sx + 18), int(sy + 12)), 2)

def draw_weapon_vendor(surf, sx, sy):
    # Vendedor visual da ilha das armas
    pygame.draw.ellipse(surf, (25, 25, 30), (int(sx - 19), int(sy + 15), 38, 10))
    pygame.draw.rect(surf, (90, 45, 25), (int(sx - 13), int(sy - 5), 26, 24), border_radius=5)
    pygame.draw.circle(surf, SKIN, (int(sx), int(sy - 17)), 12)
    pygame.draw.arc(surf, BLACK, (int(sx - 12), int(sy - 30), 24, 18), 0, math.pi, 4)
    pygame.draw.rect(surf, (55, 35, 25), (int(sx - 17), int(sy - 31), 34, 7), border_radius=3)
    tag = get_font(13).render("VENDEDOR", True, GOLD)
    surf.blit(tag, (int(sx - tag.get_width() / 2), int(sy - 48)))

def draw_pirate(surf, sx, sy, npc):
    col = WHITE if npc.hit_flash > 0 else ((115, 115, 145) if npc.confused_timer > 0 else (45, 45, 55))
    pygame.draw.circle(surf, col, (int(sx), int(sy)), 15)
    pygame.draw.circle(surf, SKIN, (int(sx), int(sy - 13)), 10)
    pygame.draw.arc(surf, RED, (int(sx - 11), int(sy - 23), 22, 14), 0, math.pi, 5)
    bw = 38
    ratio = max(0.0, npc.hp / npc.max_hp)
    pygame.draw.rect(surf, BLACK, (int(sx - bw//2), int(sy - 34), bw, 6))
    pygame.draw.rect(surf, RED, (int(sx - bw//2 + 1), int(sy - 33), int((bw - 2) * ratio), 4))
    lbl = get_font(12).render(f"Lv.{npc.level}", True, WHITE)
    surf.blit(lbl, (int(sx - lbl.get_width() // 2), int(sy - 48)))
    if npc.confused_timer > 0:
        confused = get_font(14).render("?", True, (210, 220, 255))
        surf.blit(confused, (int(sx + 12), int(sy - 32)))

def draw_faction_selection(surf, w, h, dt):
    player.anim_timer += dt
    bob = math.sin(player.anim_timer * 5) * 3
    surf.fill((14, 55, 105))
    pygame.draw.rect(surf, (18, 80, 145), (0, int(h * 0.16), w, int(h * 0.72)))

    title = get_font(28 if w > 500 else 22).render("ESCOLHA SEU LADO", True, GOLD)
    sub = get_font(16).render("Toque em uma opcao para comecar a aventura", True, WHITE)
    surf.blit(title, (w // 2 - title.get_width() // 2, int(h * 0.06)))
    surf.blit(sub, (w // 2 - sub.get_width() // 2, int(h * 0.06) + 36))

    marine_rect, pirate_rect = get_selection_rects(w, h)

    pygame.draw.rect(surf, (25, 50, 95), marine_rect, border_radius=16)
    pygame.draw.rect(surf, WHITE, marine_rect, 3, border_radius=16)
    draw_character_outfit(surf, marine_rect.centerx, marine_rect.y + 62, bob, player.anim_timer * 4, "marine")
    m_title = get_font(22).render("MARINHEIRO", True, WHITE)
    m_desc = get_font(14).render("Uniforme Branco da Marinha", True, (180, 225, 255))
    surf.blit(m_title, (marine_rect.centerx - m_title.get_width() // 2, marine_rect.bottom - 68))
    surf.blit(m_desc, (marine_rect.centerx - m_desc.get_width() // 2, marine_rect.bottom - 38))

    pygame.draw.rect(surf, (85, 25, 30), pirate_rect, border_radius=16)
    pygame.draw.rect(surf, GOLD, pirate_rect, 3, border_radius=16)
    draw_character_outfit(surf, pirate_rect.centerx, pirate_rect.y + 62, bob, player.anim_timer * 4, "pirate")
    p_title = get_font(22).render("PIRATA", True, GOLD)
    p_desc = get_font(14).render("Roupa do Luffy (Chapeu de Palha)", True, (255, 220, 180))
    surf.blit(p_title, (pirate_rect.centerx - p_title.get_width() // 2, pirate_rect.bottom - 68))
    surf.blit(p_desc, (pirate_rect.centerx - p_desc.get_width() // 2, pirate_rect.bottom - 38))

# Converte coordenadas de toque do Pygame para pixels da tela.
# Alguns dispositivos enviam valores normalizados (0 a 1); outros podem
# fornecer coordenadas ja em pixels. Esta funcao aceita os dois formatos.
def finger_to_pixels(finger_x, finger_y, width, height):
    if 0.0 <= finger_x <= 1.0 and 0.0 <= finger_y <= 1.0:
        return int(finger_x * width), int(finger_y * height)
    return int(finger_x), int(finger_y)


# ================= VISUAL 3D / CAMERA EM PERSPECTIVA =================
# O jogo continua em Pygame 2D, mas o mundo recebe perspectiva isometrica,
# profundidade, sombras, relevo e objetos com volume (compatível com Pydroid 3).
WORLD_SCALE_X = 0.96
WORLD_SCALE_Y = 0.70
GROUND_ANCHOR = 0.66

def world_to_screen(wx, wy, cam_player_x, cam_player_y, w, h):
    return (int(w * 0.5 + (wx - cam_player_x) * WORLD_SCALE_X),
            int(h * GROUND_ANCHOR + (wy - cam_player_y) * WORLD_SCALE_Y))

def draw_ocean_depth(surf, w, h, tick):
    # Faixas discretas simulam profundidade e reflexos do mar.
    surf.fill((8, 55, 105))
    for band in range(8):
        yy = int(h * band / 8)
        col = (10 + band, 67 + band * 5, 119 + band * 7)
        pygame.draw.rect(surf, col, (0, yy, w, h // 8 + 2))
    for i in range(22):
        x = (i * 137 + int(tick * (18 + i % 4))) % (w + 80) - 40
        y = (i * 83 + int(math.sin(tick * 0.8 + i) * 10)) % max(1, h)
        pygame.draw.arc(surf, (45, 142, 190), (x, y, 38, 12), 0.1, 2.8, 2)

def draw_3d_tree(surf, x, y, scale=1.0, variant=0):
    # Sombra, tronco lateral iluminado e copa em camadas.
    x, y = int(x), int(y)
    sh_w = max(12, int(35 * scale))
    pygame.draw.ellipse(surf, (25, 75, 53), (x-sh_w//2, y-4, sh_w, max(5, int(12*scale))))
    trunk_w = max(4, int(9 * scale)); trunk_h = max(10, int(25 * scale))
    pygame.draw.polygon(surf, (91, 55, 28), [(x-trunk_w//2,y-5),(x+trunk_w//2,y-5),(x+trunk_w,y-trunk_h),(x-trunk_w,y-trunk_h)])
    pygame.draw.line(surf, (175, 117, 62), (x-1,y-7), (x-2,y-trunk_h), max(1,int(2*scale)))
    colors=[(38,119,54),(48,145,61),(65,166,72)]
    c=colors[variant%len(colors)]
    r=max(8,int(19*scale))
    pygame.draw.circle(surf, (22,83,43), (x+3,y-trunk_h+2), r+3)
    pygame.draw.circle(surf, c, (x,y-trunk_h), r)
    pygame.draw.circle(surf, (100,190,91), (x-r//3,y-trunk_h-r//3), max(3,r//2))

def draw_3d_building(surf, x, y, scale=1.0, color=(180,132,82)):
    x,y=int(x),int(y); ww=max(22,int(46*scale)); hh=max(18,int(34*scale)); d=max(6,int(11*scale))
    pygame.draw.ellipse(surf,(30,65,50),(x-ww//2,y-3,ww,max(5,int(10*scale))))
    front=[(x-ww//2,y-hh),(x+ww//2,y-hh),(x+ww//2,y),(x-ww//2,y)]
    side=[(x+ww//2,y-hh),(x+ww//2+d,y-hh-d//2),(x+ww//2+d,y-d//2),(x+ww//2,y)]
    roof=[(x-ww//2-3,y-hh),(x,y-hh-d),(x+ww//2+3,y-hh)]
    pygame.draw.polygon(surf, tuple(max(0,v-35) for v in color), side)
    pygame.draw.polygon(surf, color, front)
    pygame.draw.polygon(surf, (105,45,35), roof)
    pygame.draw.rect(surf,(78,48,32),(x-5,y-17,10,17))
    pygame.draw.rect(surf,(245,207,105),(x-ww//2+6,y-hh+8,7,7))

def draw_3d_island(surf, isl, sx, sy, tick, idx):
    r=isl['r']; rx=int(r*WORLD_SCALE_X); ry=int(r*WORLD_SCALE_Y)
    # Sombra projetada e camadas elevadas da costa.
    pygame.draw.ellipse(surf,(5,39,72),(sx-rx-15,sy-ry+18,2*rx+30,2*ry+30))
    pygame.draw.ellipse(surf,(185,157,105),(sx-rx,sy-ry,2*rx,2*ry))
    pygame.draw.ellipse(surf,(235,207,151),(sx-rx+9,sy-ry+7,2*rx-18,2*ry-14))
    pygame.draw.ellipse(surf,isl['color'],(sx-rx+34,sy-ry+25,2*rx-68,2*ry-50))
    pygame.draw.ellipse(surf,tuple(max(0,c-28) for c in isl['color']),(sx-rx+34,sy-ry+25,2*rx-68,2*ry-50),5)
    # Rochas em pontos fixos, para dar volume à borda.
    for k in range(12):
        a=(k/12)*math.tau + idx*0.37
        px=sx+math.cos(a)*(rx-12); py=sy+math.sin(a)*(ry-8)
        pygame.draw.ellipse(surf,(120,111,91),(int(px-9),int(py-4),18,9))
        pygame.draw.arc(surf,(205,194,163),(int(px-8),int(py-5),16,8),0.2,2.8,2)
    # Vegetacao/edificacoes posicionadas deterministicamente no terreno.
    rng=random.Random(900+idx)
    inner_rx=max(30,rx-100); inner_ry=max(25,ry-75)
    for n in range(13):
        a=rng.random()*math.tau; dist=rng.uniform(0.18,0.82)
        tx=sx+math.cos(a)*inner_rx*dist; ty=sy+math.sin(a)*inner_ry*dist
        sc=0.62 + ((ty-sy+inner_ry)/(2*inner_ry))*0.45
        if n in (2,8):
            draw_3d_building(surf,tx,ty,sc,(174,126,75) if idx%2==0 else (135,145,157))
        else:
            draw_3d_tree(surf,tx,ty,sc,n+idx)


# Loop principal
running = True
while running:
    dt = min(0.05, clock.tick(60) / 1000.0)
    W, H = screen.get_size()
    ui = get_ui_layout(W, H)

    for event in pygame.event.get():
        if event.type == pygame.QUIT:
            running = False
        elif event.type == pygame.VIDEORESIZE:
            W, H = event.w, event.h
            screen = pygame.display.set_mode((W, H), pygame.RESIZABLE)
            ui = get_ui_layout(W, H)
        elif event.type == pygame.FINGERDOWN:
            px, py = finger_to_pixels(event.x, event.y, W, H)
            handle_pointer_down(event.finger_id, px, py, ui)
        elif event.type == pygame.FINGERMOTION:
            px, py = finger_to_pixels(event.x, event.y, W, H)
            active_touches[event.finger_id] = (px, py)
            if event.finger_id == joy_touch_id:
                update_joystick(px, py, ui)
        elif event.type == pygame.FINGERUP:
            handle_pointer_up(event.finger_id, ui)
        elif event.type == pygame.MOUSEBUTTONDOWN:
            handle_pointer_down("mouse", event.pos[0], event.pos[1], ui)
        elif event.type == pygame.MOUSEMOTION and "mouse" in active_touches:
            active_touches["mouse"] = event.pos
            if joy_touch_id == "mouse":
                update_joystick(event.pos[0], event.pos[1], ui)
        elif event.type == pygame.MOUSEBUTTONUP:
            handle_pointer_up("mouse", ui)
        elif event.type == pygame.KEYDOWN and game_state == "playing":
            now = pygame.time.get_ticks() / 1000.0
            key_dir = None
            if event.key in (pygame.K_w, pygame.K_UP): key_dir = "up"
            elif event.key in (pygame.K_s, pygame.K_DOWN): key_dir = "down"
            elif event.key in (pygame.K_a, pygame.K_LEFT): key_dir = "left"
            elif event.key in (pygame.K_d, pygame.K_RIGHT): key_dir = "right"
            if key_dir:
                if now - last_tap_time[key_dir] <= 0.28:
                    trigger_dash(key_dir)
                    last_tap_time[key_dir] = 0.0
                else:
                    last_tap_time[key_dir] = now

    if game_state == "select_faction":
        draw_faction_selection(screen, W, H, dt)
        pygame.display.flip()
        continue

    # Cooldowns e timers
    if player.attack_anim > 0:
        player.attack_anim = max(0.0, player.attack_anim - dt)
    if player.hurt_flash > 0:
        player.hurt_flash = max(0.0, player.hurt_flash - dt)
    if player.dash_cd > 0:
        player.dash_cd = max(0.0, player.dash_cd - dt)
    for sk in SKILLS:
        if sk["timer"] > 0:
            sk["timer"] = max(0.0, sk["timer"] - dt)
    for i in range(5):
        if player.fruit_cooldowns[i] > 0:
            player.fruit_cooldowns[i] = max(0.0, player.fruit_cooldowns[i] - dt)
    for skill_name in player.usopp_cooldowns:
        if player.usopp_cooldowns[skill_name] > 0:
            player.usopp_cooldowns[skill_name] = max(0.0, player.usopp_cooldowns[skill_name] - dt)

    # Movimento: Impulso (Dash) ou Movimento Normal
    if player.dash_timer > 0 and not shop_open:
        player.dash_timer = max(0.0, player.dash_timer - dt)
        dash_speed = 21.0  # Alta velocidade em distancia curta
        player.x += player.dash_vx * dash_speed * 60 * dt
        player.y += player.dash_vy * dash_speed * 60 * dt
        player.in_water = check_in_water(player.x, player.y)
    else:
        keys = pygame.key.get_pressed()
        mx = joy_vec[0]
        my = joy_vec[1]
        if dpad_state["left"] or keys[pygame.K_a] or keys[pygame.K_LEFT]:
            mx -= 1.0
        if dpad_state["right"] or keys[pygame.K_d] or keys[pygame.K_RIGHT]:
            mx += 1.0
        if dpad_state["up"] or keys[pygame.K_w] or keys[pygame.K_UP]:
            my -= 1.0
        if dpad_state["down"] or keys[pygame.K_s] or keys[pygame.K_DOWN]:
            my += 1.0

        mag = math.hypot(mx, my)
        if mag > 0.05 and not shop_open:
            mx /= max(1.0, mag)
            my /= max(1.0, mag)
            player.facing_x = mx / math.hypot(mx, my)
            player.facing_y = my / math.hypot(mx, my)
            player.in_water = check_in_water(player.x, player.y)

            if player.boarded and player.active_boat is not None:
                spd = player.active_boat["speed"] * (1.0 if player.in_water else 0.45)
            else:
                spd = 3.2 if player.in_water else 5.8

            player.x += mx * spd * 60 * dt
            player.y += my * spd * 60 * dt
            player.walk_cycle += dt * 12
        else:
            player.in_water = check_in_water(player.x, player.y)

    # Limites do mundo calculados pelas dimensoes de todas as ilhas.
    # Os limites antigos (6300, 5700) bloqueavam o jogador antes de
    # chegar a ilhas como Arlong Park, Baratie e Ilha das Armas.
    world_min_x = 100
    world_min_y = 100
    world_max_x = max(isl["x"] + isl["r"] for isl in ISLANDS) + 200
    world_max_y = max(isl["y"] + isl["r"] for isl in ISLANDS) + 200
    player.x = max(world_min_x, min(world_max_x, player.x))
    player.y = max(world_min_y, min(world_max_y, player.y))

    # Regeneracao passiva lenta
    if player.hp < player.max_hp:
        player.hp = min(player.max_hp, player.hp + player.max_hp * 0.015 * dt)

    # Atualizacao dos NPCs
    for npc in npcs:
        if npc.hit_flash > 0:
            npc.hit_flash = max(0.0, npc.hit_flash - dt)
        if npc.confused_timer > 0:
            npc.confused_timer = max(0.0, npc.confused_timer - dt)

        if not npc.alive:
            npc.respawn_timer -= dt
            if npc.respawn_timer <= 0:
                npc.spawn()
            continue

        isl = ISLANDS[npc.island_idx]
        dist_player = math.hypot(player.x - npc.x, player.y - npc.y)

        if dist_player < 340 and not player.boarded and npc.confused_timer <= 0:
            if dist_player > 42:
                nx = (player.x - npc.x) / dist_player
                ny = (player.y - npc.y) / dist_player
                next_x = npc.x + nx * 135 * dt
                next_y = npc.y + ny * 135 * dt
                if math.hypot(next_x - isl["x"], next_y - isl["y"]) <= isl["r"] - 40:
                    npc.x = next_x
                    npc.y = next_y
            else:
                npc.atk_cd -= dt
                if npc.atk_cd <= 0:
                    npc.atk_cd = 1.25
                    dmg_taken = max(1, npc.atk - int(player.level * 0.3))
                    player.hp -= dmg_taken
                    player.hurt_flash = 0.15
                    add_float_text(player.x, player.y - 40, f"-{dmg_taken}", RED)
                    if player.hp <= 0:
                        player.hp = player.max_hp
                        player.x, player.y = 1800.0, 1800.0
                        player.boarded = False
                        add_float_text(player.x, player.y - 60, "Derrotado! Voltou a Foosha", RED)

    # Atualizar textos flutuantes
    for ft in floating_texts[:]:
        ft[1] -= 38 * dt
        ft[4] -= dt
        if ft[4] <= 0:
            floating_texts.remove(ft)

    # ================= RENDERIZACAO 3D EM PERSPECTIVA =================
    cam_x = player.x - W * 0.5 / WORLD_SCALE_X
    cam_y = player.y
    draw_ocean_depth(screen, W, H, player.anim_timer)

    current_island_name = "Alto Mar"
    for idx, isl in enumerate(ISLANDS):
        sx, sy = world_to_screen(isl["x"], isl["y"], player.x, player.y, W, H)
        rx, ry = int(isl["r"]*WORLD_SCALE_X), int(isl["r"]*WORLD_SCALE_Y)
        if math.hypot(player.x-isl["x"], player.y-isl["y"]) <= isl["r"]:
            current_island_name = isl["name"]
        if -rx-100 <= sx <= W+rx+100 and -ry-120 <= sy <= H+ry+120:
            draw_3d_island(screen, isl, sx, sy, player.anim_timer, idx)
            lbl=get_font(18).render(f"{isl['name']}  |  NPC Lv.{isl['npc_lv']}",True,WHITE)
            shadow=get_font(18).render(f"{isl['name']}  |  NPC Lv.{isl['npc_lv']}",True,(20,35,30))
            screen.blit(shadow,(sx-lbl.get_width()//2+2,sy-ry+35+2))
            screen.blit(lbl,(sx-lbl.get_width()//2,sy-ry+35))

    # Docas com tabuas em perspectiva.
    for dock in DOCKS:
        dx,dy=world_to_screen(dock["x"],dock["y"],player.x,player.y,W,H)
        if -100<=dx<=W+100 and -80<=dy<=H+80:
            pygame.draw.ellipse(screen,(20,65,90),(dx-42,dy+10,88,20))
            pygame.draw.polygon(screen,(112,70,37),[(dx-35,dy-17),(dx+32,dy-17),(dx+43,dy+9),(dx-27,dy+9)])
            pygame.draw.polygon(screen,(185,126,66),[(dx-35,dy-17),(dx+32,dy-17),(dx+25,dy-8),(dx-30,dy-8)])
            for plank in range(4):
                xx=dx-25+plank*17
                pygame.draw.line(screen,(83,49,27),(xx,dy-14),(xx+5,dy+5),2)
            dlbl=get_font(12).render("DOCA",True,GOLD); screen.blit(dlbl,(dx-dlbl.get_width()//2,dy-36))

    vendor_x,vendor_y=world_to_screen(ISLANDS[7]["x"],ISLANDS[7]["y"],player.x,player.y,W,H)
    if -80<=vendor_x<=W+80 and -80<=vendor_y<=H+80:
        draw_weapon_vendor(screen,vendor_x,vendor_y)
    fruit_vendor_x,fruit_vendor_y=world_to_screen(ISLANDS[7]["x"]+145,ISLANDS[7]["y"]+35,player.x,player.y,W,H)
    if -80<=fruit_vendor_x<=W+80 and -80<=fruit_vendor_y<=H+80:
        draw_weapon_vendor(screen,fruit_vendor_x,fruit_vendor_y)
        fruit_tag=get_font(13).render("VENDEDOR DE FRUTAS",True,(180,255,180))
        screen.blit(fruit_tag,(fruit_vendor_x-fruit_tag.get_width()//2,fruit_vendor_y-64))

    # Ordena personagens pela profundidade: quem esta mais ao fundo aparece atras.
    visible_npcs=[n for n in npcs if n.alive and abs(n.x-player.x)<W*0.8 and abs(n.y-player.y)<H*1.2]
    visible_npcs.sort(key=lambda n:n.y)
    for npc in visible_npcs:
        nx,ny=world_to_screen(npc.x,npc.y,player.x,player.y,W,H)
        if -70<=nx<=W+70 and -90<=ny<=H+90:
            scale=max(0.72,min(1.20,0.88+(npc.y-player.y)/1500.0))
            pygame.draw.ellipse(screen,(15,48,40),(int(nx-17*scale),int(ny+10*scale),int(34*scale),int(11*scale)))
            if abs(scale-1.0)>0.04:
                temp=pygame.Surface((70,90),pygame.SRCALPHA)
                draw_pirate(temp,35,48,npc)
                temp=pygame.transform.smoothscale(temp,(int(70*scale),int(90*scale)))
                screen.blit(temp,(int(nx-35*scale),int(ny-48*scale)))
            else:
                draw_pirate(screen,nx,ny,npc)

    # Sombra e brilho no personagem principal para destacar o volume.
    player_screen_x,player_screen_y=W//2,int(H*GROUND_ANCHOR)
    pygame.draw.ellipse(screen,(8,43,55),(player_screen_x-24,player_screen_y+15,48,17))
    pygame.draw.ellipse(screen,(75,120,125),(player_screen_x-17,player_screen_y+17,34,8))
    draw_luffy(screen,player_screen_x,player_screen_y,dt)

    for fx,fy,txt,col,_ in floating_texts:
        tx,ty=world_to_screen(fx,fy,player.x,player.y,W,H)
        surf_txt=get_font(17).render(txt,True,col)
        screen.blit(surf_txt,(tx-surf_txt.get_width()//2,ty))

    # ================= HUD & CONTROLES MOBILE =================
    pygame.draw.rect(screen, (15, 20, 32), (10, 10, 250, 82), border_radius=12)
    pygame.draw.rect(screen, GOLD if player.faction == "pirate" else MARINE_BLUE, (10, 10, 250, 82), 2, border_radius=12)

    fac_txt = "PIRATA" if player.faction == "pirate" else "MARINHA"
    t_lv = get_font(16).render(f"{fac_txt} | LV.{player.level} | KILLS: {player.kills}", True, WHITE)
    t_mon = get_font(16).render(f"DINHEIRO: {player.money} R$ | {current_island_name}", True, GOLD)
    screen.blit(t_lv, (20, 18))
    screen.blit(t_mon, (20, 40))
    weapon_names = {"normal": "Punhos", "zoro": "3 Espadas", "mihawk": "Yoru", "usopp": "Estilingue"}
    fruit_label = player.fruit["name"] if player.fruit else "Nenhuma"
    wpn_lbl = get_font(12).render(f"FRUTA: {fruit_label[:23]}", True, (180, 220, 255))
    screen.blit(wpn_lbl, (20, 56))

    hp_ratio = max(0.0, player.hp / player.max_hp)
    pygame.draw.rect(screen, BLACK, (20, 65, 228, 16), border_radius=6)
    pygame.draw.rect(screen, (50, 210, 80), (22, 67, int(224 * hp_ratio), 12), border_radius=5)
    hp_lbl = get_font(12).render(f"HP: {int(player.hp)}/{player.max_hp}", True, WHITE)
    screen.blit(hp_lbl, (134 - hp_lbl.get_width() // 2, 66))

    pygame.draw.rect(screen, BTN_BG, ui["boat_btn"], border_radius=10)
    pygame.draw.rect(screen, GOLD, ui["boat_btn"], 2, border_radius=10)
    b_lbl = get_font(15).render("LOJA DE BARCOS", True, GOLD)
    screen.blit(b_lbl, (ui["boat_btn"].centerx - b_lbl.get_width() // 2, ui["boat_btn"].centery - b_lbl.get_height() // 2))

    near_weapon_shop = math.hypot(player.x - ISLANDS[7]["x"], player.y - ISLANDS[7]["y"]) < 210
    if near_weapon_shop:
        pygame.draw.rect(screen, BTN_BG, ui["weapon_btn"], border_radius=10)
        pygame.draw.rect(screen, GOLD, ui["weapon_btn"], 2, border_radius=10)
        w_lbl = get_font(14).render("COMPRAR ARMAS", True, GOLD)
        screen.blit(w_lbl, (ui["weapon_btn"].centerx - w_lbl.get_width() // 2, ui["weapon_btn"].centery - w_lbl.get_height() // 2))
    near_fruit_vendor = math.hypot(player.x - (ISLANDS[7]["x"] + 145), player.y - (ISLANDS[7]["y"] + 35)) < 230
    if near_fruit_vendor:
        pygame.draw.rect(screen, BTN_BG, ui["fruit_btn"], border_radius=10)
        pygame.draw.rect(screen, (120, 255, 150), ui["fruit_btn"], 2, border_radius=10)
        f_lbl = get_font(14).render("COMPRAR FRUTAS", True, (150, 255, 170))
        screen.blit(f_lbl, (ui["fruit_btn"].centerx - f_lbl.get_width() // 2, ui["fruit_btn"].centery - f_lbl.get_height() // 2))
    pygame.draw.rect(screen, (25, 45, 65), ui["inventory_btn"], border_radius=10)
    pygame.draw.rect(screen, (150, 210, 255), ui["inventory_btn"], 2, border_radius=10)
    inv_lbl = get_font(14).render("MOCHILA DE FRUTAS", True, WHITE)
    screen.blit(inv_lbl, (ui["inventory_btn"].centerx - inv_lbl.get_width() // 2, ui["inventory_btn"].centery - inv_lbl.get_height() // 2))

    if player.active_boat is not None:
        pygame.draw.rect(screen, BTN_ACTIVE if player.boarded else BTN_BG, ui["board_btn"], border_radius=10)
        pygame.draw.rect(screen, WHITE, ui["board_btn"], 2, border_radius=10)
        brd_txt = "DESCER DO BARCO" if player.boarded else "SUBIR NO BARCO"
        brd_lbl = get_font(14).render(brd_txt, True, BLACK if player.boarded else WHITE)
        screen.blit(brd_lbl, (ui["board_btn"].centerx - brd_lbl.get_width() // 2, ui["board_btn"].centery - brd_lbl.get_height() // 2))

    pygame.draw.circle(screen, (30, 35, 50), (ui["joy_cx"], ui["joy_cy"]), ui["joy_r"], 3)
    knob_x = int(ui["joy_cx"] + joy_vec[0] * ui["joy_r"] * 0.7)
    knob_y = int(ui["joy_cy"] + joy_vec[1] * ui["joy_r"] * 0.7)
    pygame.draw.circle(screen, BTN_ACTIVE if joy_touch_id is not None else (180, 190, 210), (knob_x, knob_y), int(ui["joy_r"] * 0.42))

    arrows = {"up": "^", "down": "v", "left": "<", "right": ">"}
    for d_key, rect in ui["dpad"].items():
        col = BTN_ACTIVE if dpad_state[d_key] else BTN_BG
        pygame.draw.rect(screen, col, rect, border_radius=10)
        pygame.draw.rect(screen, (120, 220, 255) if player.dash_cd <= 0 else WHITE, rect, 2, border_radius=10)
        albl = get_font(20).render(arrows[d_key], True, WHITE)
        screen.blit(albl, (rect.centerx - albl.get_width() // 2, rect.centery - albl.get_height() // 2))

    pygame.draw.circle(screen, RED, (ui["atk_cx"], ui["atk_cy"]), ui["atk_r"])
    pygame.draw.circle(screen, WHITE, (ui["atk_cx"], ui["atk_cy"]), ui["atk_r"], 3)
    atk_lbl = get_font(16).render("SOCO", True, WHITE)
    screen.blit(atk_lbl, (ui["atk_cx"] - atk_lbl.get_width() // 2, ui["atk_cy"] - atk_lbl.get_height() // 2))

    for idx, sx, sy, sr in ui["skill_btns"]:
        if player.weapon == "usopp" and idx in (0, 1):
            skill_name = "smoke" if idx == 0 else "pepper"
            label = "FUMACA" if idx == 0 else "PIMENTA"
            cooldown = player.usopp_cooldowns[skill_name]
            ready = cooldown <= 0
            pygame.draw.circle(screen, (35, 115, 130) if ready else (65, 70, 80), (sx, sy), sr)
            pygame.draw.circle(screen, GOLD if ready else (140, 140, 150), (sx, sy), sr, 2)
            shown = label if ready else f"{cooldown:.1f}s"
            s_txt = get_font(10).render(shown, True, WHITE)
        elif player.fruit is not None:
            cooldown = player.fruit_cooldowns[idx]
            ready = cooldown <= 0
            pygame.draw.circle(screen, (35, 125, 75) if ready else (65, 70, 80), (sx, sy), sr)
            pygame.draw.circle(screen, (130, 255, 160) if ready else (140, 140, 150), (sx, sy), sr, 2)
            label = player.fruit["moves"][idx][:7].upper()
            s_txt = get_font(9).render(label if ready else f"{cooldown:.1f}s", True, WHITE)
        else:
            sk = SKILLS[idx]
            unlocked = player.kills >= sk["req"] and player.faction != "marine"
            ready = unlocked and sk["timer"] <= 0
            pygame.draw.circle(screen, (35, 115, 210) if ready else (35, 35, 42), (sx, sy), sr)
            pygame.draw.circle(screen, GOLD if ready else (100, 100, 110), (sx, sy), sr, 2)
            if player.faction == "marine":
                s_txt = get_font(10).render("SEM", True, (180, 180, 180))
            elif not unlocked:
                s_txt = get_font(11).render(f"{sk['req']}K", True, (200, 120, 120))
            elif sk["timer"] > 0:
                s_txt = get_font(13).render(f"{sk['timer']:.1f}s", True, WHITE)
            else:
                s_txt = get_font(11).render(sk["name"][:6], True, WHITE)
        screen.blit(s_txt, (sx - s_txt.get_width() // 2, sy - s_txt.get_height() // 2))

    if shop_open:
        pygame.draw.rect(screen, (20, 26, 40), ui["modal_rect"], border_radius=16)
        pygame.draw.rect(screen, GOLD, ui["modal_rect"], 3, border_radius=16)
        shop_title = ("ESTALEIRO - COMPRAR BARCOS" if shop_mode == "boats" else
                      ("LOJA DE ARMAS - ILHA 8" if shop_mode == "weapons" else
                       ("MOCHILA DE FRUTAS" if shop_mode == "inventory" else "MERCADO DE FRUTAS - ILHA 8")))
        title_s = get_font(20).render(shop_title, True, GOLD)
        screen.blit(title_s, (ui["modal_rect"].x + 18, ui["modal_rect"].y + 14))
        balance_s = get_font(12).render(f"SEU DINHEIRO: {player.money:,} R$".replace(",", "."), True, (150, 255, 170))
        screen.blit(balance_s, (ui["modal_rect"].x + 18, ui["modal_rect"].y + 36))

        pygame.draw.rect(screen, RED, ui["close_rect"], border_radius=8)
        xlbl = get_font(18).render("X", True, WHITE)
        screen.blit(xlbl, (ui["close_rect"].centerx - xlbl.get_width() // 2, ui["close_rect"].centery - xlbl.get_height() // 2))

        for idx, ir in ui["shop_items"]:
            if shop_mode == "fruits":
                fruit_idx = fruit_shop_page * 6 + idx
                if fruit_idx >= len(FRUIT_CATALOG):
                    continue
                fruit = FRUIT_CATALOG[fruit_idx]
                owned = any(f["id"] == fruit["id"] for f in player.fruit_inventory) or (player.fruit is not None and player.fruit["id"] == fruit["id"])
                equipped = player.fruit is not None and player.fruit["id"] == fruit["id"]
                name = f"{fruit['name']} ({fruit['rarity'].upper()})"
                status_str = "EQUIPADA" if equipped else ("NA MOCHILA" if owned else f"PRECO: {fruit['cost']:,} R$".replace(",", "."))
            elif shop_mode == "inventory":
                fruit_idx = fruit_inventory_page * 6 + idx
                if fruit_idx >= len(player.fruit_inventory):
                    continue
                fruit = player.fruit_inventory[fruit_idx]
                owned = True
                equipped = player.selected_inventory_fruit == fruit["id"]
                name = fruit["name"]
                if player.fruit is not None and player.fruit["id"] == fruit["id"]:
                    status_str = "EM USO"
                elif fruit["id"] in player.stored_fruits:
                    status_str = "GUARDADA - TOQUE PARA SELECIONAR"
                else:
                    status_str = "NA MOCHILA - TOQUE PARA SELECIONAR"
            elif shop_mode == "boats":
                boat = BOAT_CATALOG[idx]
                owned = boat["id"] in player.owned_boats
                equipped = player.active_boat == boat
                name = f"{boat['name']} - Vel: {boat['speed']}"
                status_str = "EQUIPADO" if equipped else ("COMPRADO (toque p/ equipar)" if owned else f"PRECO: {boat['cost']} R$")
            elif shop_mode == "weapons":
                # Nao tenta desenhar um item se o indice nao existir.
                if not (0 <= idx < len(WEAPON_CATALOG)):
                    continue
                weapon = WEAPON_CATALOG[idx]
                owned = weapon["id"] in player.owned_weapons
                equipped = player.weapon == weapon["id"]
                name = weapon["name"]
                status_str = "EQUIPADO" if equipped else ("COMPRADO (toque p/ equipar)" if owned else f"PRECO: {weapon['cost']:,} R$".replace(",", "."))
            pygame.draw.rect(screen, (38, 48, 70) if not equipped else (35, 88, 58), ir, border_radius=10)
            pygame.draw.rect(screen, GOLD if equipped else (105, 130, 165), ir, 2, border_radius=10)
            # Botao visual de acao grande; a linha inteira tambem aceita toque.
            action_rect = pygame.Rect(ir.right - 112, ir.y + max(4, (ir.height - 32) // 2), 100, min(34, ir.height - 6))
            action_label = "EM USO" if equipped else ("EQUIPAR" if owned else "COMPRAR")
            if shop_mode == "inventory":
                action_label = "SELECIONAR"
            elif shop_mode == "boats" and owned:
                action_label = "EQUIPAR"
            action_color = (40, 125, 75) if (owned or equipped) else (25, 105, 150)
            pygame.draw.rect(screen, action_color, action_rect, border_radius=8)
            pygame.draw.rect(screen, WHITE, action_rect, 1, border_radius=8)
            n_lbl = get_font(14 if modal_w < 430 else 15).render(name[:34], True, WHITE)
            c_lbl = get_font(11).render(status_str[:42], True, GOLD if not owned else (150, 255, 170))
            screen.blit(n_lbl, (ir.x + 10, ir.y + 5))
            screen.blit(c_lbl, (ir.x + 10, ir.y + max(24, ir.height - 21)))
            a_lbl = get_font(11).render(action_label, True, WHITE)
            screen.blit(a_lbl, (action_rect.centerx - a_lbl.get_width() // 2, action_rect.centery - a_lbl.get_height() // 2))
        if shop_mode in ("fruits", "inventory"):
            for rect, label in ((ui["fruit_prev"], "< VOLTAR"), (ui["fruit_next"], "PROXIMA >")):
                pygame.draw.rect(screen, BTN_BG, rect, border_radius=7)
                pygame.draw.rect(screen, GOLD, rect, 1, border_radius=7)
                page_label = get_font(12).render(label, True, WHITE)
                screen.blit(page_label, (rect.centerx - page_label.get_width() // 2, rect.centery - page_label.get_height() // 2))
            if shop_mode == "fruits":
                page_txt = get_font(12).render(f"PAGINA {fruit_shop_page + 1}/5  |  30 FRUTAS", True, WHITE)
            else:
                total_pages = max(1, (len(player.fruit_inventory) + 5) // 6)
                page_txt = get_font(12).render(f"PAGINA {fruit_inventory_page + 1}/{total_pages}  |  {len(player.fruit_inventory)} FRUTAS", True, WHITE)
            screen.blit(page_txt, (ui["modal_rect"].centerx - page_txt.get_width() // 2, ui["modal_rect"].bottom - 38))
            if shop_mode == "inventory":
                save_rect = pygame.Rect(ui["modal_rect"].x + 112, ui["modal_rect"].bottom - 78, 112, 32)
                eat_rect = pygame.Rect(ui["modal_rect"].right - 224, ui["modal_rect"].bottom - 78, 112, 32)
                pygame.draw.rect(screen, (45, 80, 120), save_rect, border_radius=7)
                pygame.draw.rect(screen, (130, 210, 255), save_rect, 2, border_radius=7)
                pygame.draw.rect(screen, (35, 115, 65), eat_rect, border_radius=7)
                pygame.draw.rect(screen, (140, 255, 160), eat_rect, 2, border_radius=7)
                save_lbl = get_font(13).render("GUARDAR", True, WHITE)
                eat_lbl = get_font(13).render("COMER", True, WHITE)
                screen.blit(save_lbl, (save_rect.centerx - save_lbl.get_width() // 2, save_rect.centery - save_lbl.get_height() // 2))
                screen.blit(eat_lbl, (eat_rect.centerx - eat_lbl.get_width() // 2, eat_rect.centery - eat_lbl.get_height() // 2))
                if player.selected_inventory_fruit is None:
                    hint = get_font(10).render("SELECIONE UMA FRUTA ACIMA", True, (190, 200, 215))
                    screen.blit(hint, (ui["modal_rect"].centerx - hint.get_width() // 2, ui["modal_rect"].bottom - 98))

    pygame.display.flip()

pygame.quit()
