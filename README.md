# Last Breath / Dernier souffle

**Hardcore companion for World of Warcraft: Forever** (interface 16001, patch 1.60.1) — by Aipickk.
**Compagnon du mode Hardcore pour World of Warcraft: Forever** (interface 16001, patch 1.60.1) — par Aipickk.

---

## Français

Dans le mode Hardcore, on n'a qu'une vie. Dernier souffle te prévient du danger **avant** qu'il soit trop tard : avant d'accepter une quête, avant de tirer un monstre, avant de quitter l'auberge.

Le mode Hardcore de Forever n'est pas encore ouvert. Sur les autres royaumes, l'addon passe en **mode entraînement** : tout fonctionne pareil, pour t'entraîner dès maintenant. Le badge en haut de la fenêtre indique **HARDCORE** ou **ENTRAÎNEMENT**.

### Ce que fait l'addon

1. **Verdict de quête** : quand un PNJ te propose une quête, un panneau à côté de la fenêtre de quête affiche **SANS DANGER**, **PRUDENCE** ou **DANGER**, avec la raison : quête Élite, de donjon ou de raid, groupe conseillé, niveau de la quête trop haut pour toi. L'onglet Quêtes juge aussi tout ton journal de quêtes.
2. **Radar hors combat** : ta cible, le monstre sous ta souris et les barres de nom proches sont vérifiés. Élites, rares élites, monstres à tête de mort et monstres bien plus forts que toi déclenchent une alerte en haut de l'écran (avec un son pour les alertes DANGER).
3. **Fiche de la zone** : en entrant dans une zone, un résumé s'affiche. L'onglet Zone liste les élites et rares élites hostiles pour ton camp, les quêtes Élite, de donjon et de raid encore à faire, et prévient si la zone est trop haute pour toi ou si c'est une nouvelle zone de Forever.
4. **Bilan avant de sortir** : pierre de foyer prête, potions et bandages dans tes sacs, usure de l'équipement, zone trop haute. Le bilan se fait tout seul quand tu quittes une ville ou une auberge.
5. **Conseils de survie** : conseils pour tout le monde, conseil de ta classe, et tes sorts de survie (nom et icône lus dans le jeu, dans ta langue) avec leur état : prêt, en recharge ou pas encore appris.
6. **Carnet des risques** : les quêtes DANGER que tu as acceptées et les combats engagés juste après une alerte DANGER sont notés, avec le bilan de la session.

### Commandes

- `/lb` : ouvrir ou fermer la fenêtre
- `/lb quete`, `/lb radar`, `/lb zone`, `/lb bilan`, `/lb survie`, `/lb carnet`, `/lb options` : ouvrir un onglet
- `/lb reset` : remettre la fenêtre et le bouton de la minicarte à leur place de départ

Bouton de la minicarte : clic gauche pour ouvrir, clic droit pour le bilan, glisser pour le déplacer. La fenêtre se rouvre toujours là où tu l'as laissée.

### Limites (règles du jeu)

Forever utilise les règles des addons de Midnight : en combat, beaucoup d'informations sont **secrètes** pour les addons (vie, noms des monstres, journal de combat). Dernier souffle travaille donc **avant** le combat ; en combat, le radar se tait. L'addon n'envoie aucun message et ne lit pas les canaux de discussion.

### Données

Élites, rares élites, quêtes Élite/donjon/raid et niveaux des zones : **Wowhead Forever** (patch 1.60.1), collectés le 13/12/2026. Noms des quêtes et des sorts : lus dans le jeu, dans ta langue.

### Installation

Décompresse le dossier `LastBreath` dans `World of Warcraft\_forever_\Interface\AddOns`.

---

## English

In Hardcore you only get one life. Last Breath warns you about danger **before** it is too late: before you accept a quest, before you pull a monster, before you leave the inn.

The Forever Hardcore ruleset is not open yet. On other rulesets, the addon runs in **training mode**: everything works the same, so you can practice right now. The badge at the top of the window shows **HARDCORE** or **TRAINING**.

### Features

1. **Quest verdict**: when an NPC offers you a quest, a panel next to the quest window shows **SAFE**, **CAREFUL** or **DANGER**, with the reason: Elite, dungeon or raid quest, suggested group, quest level too high for you. The Quests tab also judges your whole quest log.
2. **Out-of-combat radar**: your target, the monster under your mouse and nearby nameplates are checked. Elites, rare elites, skull-level monsters and monsters far above your level trigger a warning at the top of the screen (with a sound for DANGER warnings).
3. **Zone sheet**: a summary pops up when you enter a zone. The Zone tab lists the elites and rare elites hostile to your faction, the Elite, dungeon and raid quests still to do, and warns you if the zone is too high for you or is a new Forever zone.
4. **Check-up before leaving**: Hearthstone ready, potions and bandages in your bags, equipment durability, zone too high. The check-up runs by itself when you leave a city or an inn.
5. **Survival tips**: tips for everyone, a tip for your class, and your survival spells (name and icon read from the game, in your language) with their state: ready, on cooldown or not learned yet.
6. **Risk log**: DANGER quests you accepted and fights started right after a DANGER warning are logged, with a summary of the session.

### Commands

- `/lb`: open or close the window
- `/lb quest`, `/lb radar`, `/lb zone`, `/lb check`, `/lb survival`, `/lb log`, `/lb options`: open a tab
- `/lb reset`: put the window and the minimap button back in their starting place

Minimap button: left click to open, right click for the check-up, drag to move it. The window always reopens where you left it.

### Limits (game rules)

Forever uses Midnight's addon rules: in combat, a lot of information is **secret** to addons (health, monster names, combat log). Last Breath therefore works **before** the fight; in combat the radar stays silent. The addon sends no messages and does not read chat channels.

### Data

Elites, rare elites, Elite/dungeon/raid quests and zone levels: **Wowhead Forever** (patch 1.60.1), collected on 2026-12-13. Quest and spell names: read from the game, in your language.

### Installation

Unzip the `LastBreath` folder into `World of Warcraft\_forever_\Interface\AddOns`.
