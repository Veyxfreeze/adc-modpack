# Another Dungeon Crawler — Modpack (Eternara)

Modpack officiel **Another Dungeon Crawler (ADC)** pour **Minecraft 26.3** / **NeoForge 26.3.0.85** (Java 25).

---

## Installation Joueurs (Prism Launcher)

1. Télécharge et installe **[Prism Launcher](https://prismlauncher.org/download/)**, puis connecte ton compte **Microsoft** (en haut à droite → *Comptes*).
2. Télécharge le fichier d'instance prêt à l'emploi (~90 Ko) :
   👉 **[Télécharger Another-Dungeon-Crawler-Prism.zip](https://github.com/Veyxfreeze/adc-modpack/raw/main/dist/Another-Dungeon-Crawler-Prism.zip)**
3. Dans Prism Launcher, clique sur **Ajouter une instance → Importer** et choisis `Another-Dungeon-Crawler-Prism.zip` *(ou glisse-dépose directement le `.zip` dans la fenêtre Prism)*.
4. Clique sur **Lancer** :
   * Prism télécharge automatiquement Minecraft `26.3`, NeoForge `26.3.0.85` et **Java 25** au premier lancement.
   * Avant chaque lancement, tous les mods ADC, les mods tiers et les shaders se mettent à jour automatiquement.
   * Le serveur **Eternara - Another Dungeon Crawler** (`eternara.duckdns.org`) est déjà pré-enregistré dans **Multijoueur**.

> **RAM** : l'instance est préconfigurée à **10 Go** (4 Go min). Si ton PC a 8 Go ou 12 Go de RAM au total, baisse-la à **6 Go** dans *Modifier l'instance → Paramètres → Java → Mémoire maximale (6144 MiB)*.

---

## Serveur dédié (Debian 13)

URL du manifeste `packwiz` :
```text
https://raw.githubusercontent.com/Veyxfreeze/adc-modpack/main/pack.toml
```

Synchronisation côté serveur (installe uniquement les mods `both` + `server`, ignore les shaders et mods client-only) :
```bash
java -jar packwiz-installer-bootstrap.jar -g -s server https://raw.githubusercontent.com/Veyxfreeze/adc-modpack/main/pack.toml
```
