# Another Dungeon Crawler — Modpack

Modpack officiel **Another Dungeon Crawler (ADC)** au format `packwiz` pour **Minecraft 26.3** / **NeoForge 26.3.0.85** (Java 25).

URL du manifeste `packwiz` :
```text
https://raw.githubusercontent.com/Veyxfreeze/adc-modpack/main/pack.toml
```

## Joueurs (Prism Launcher)

1. Installe [Prism Launcher](https://prismlauncher.org/) et connecte ton compte Microsoft.
2. Importe le `.zip` d'instance fourni (ou crée une instance Minecraft **26.3** + **NeoForge 26.3.0.85** avec `packwiz-installer-bootstrap.jar` dans `.minecraft/` et la commande avant lancement ci-dessous) :
   ```text
   "$INST_JAVA" -jar packwiz-installer-bootstrap.jar https://raw.githubusercontent.com/Veyxfreeze/adc-modpack/main/pack.toml
   ```
3. Clique sur **Lancer** : les mods ADC, les mods tiers et les shaders se mettent à jour automatiquement avant chaque session.

## Serveur dédié (Debian 13)

Dans le dossier du serveur NeoForge :
```bash
java -jar packwiz-installer-bootstrap.jar -g -s server https://raw.githubusercontent.com/Veyxfreeze/adc-modpack/main/pack.toml
```
Le flag `-s server` n'installe que les mods `both` + `server` (et ignore automatiquement les shaders et mods client-only).
