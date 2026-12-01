# Déploiement & Mise à jour — Serveur dédié Debian 13

Serveur ciblé : `/opt/minecraft` — **12 Go RAM** — **Minecraft 26.3 / NeoForge 26.3.0.85 / Java 25**.

---

## 1. Installation unique en SSH sur Debian 13

### A. Télécharger le script de mise à jour et les flags JVM 12 Go
```bash
sudo curl -fsSL https://raw.githubusercontent.com/Veyxfreeze/adc-modpack/main/scripts/debian/update-adc.sh -o /opt/minecraft/update-adc.sh
sudo chmod +x /opt/minecraft/update-adc.sh
sudo ln -sf /opt/minecraft/update-adc.sh /usr/local/bin/adc-update

# Configurer les 12 Go de RAM pour NeoForge (run.sh lit automatiquement user_jvm_args.txt)
sudo curl -fsSL https://raw.githubusercontent.com/Veyxfreeze/adc-modpack/main/scripts/debian/user_jvm_args.txt -o /opt/minecraft/user_jvm_args.txt
```

### B. Indiquer le nom de ton service `systemd` (s'il ne s'appelle pas `minecraft`)
Vérifie le nom exact de ton service :
```bash
systemctl list-units --type=service | grep -iE 'mc|mine|neo|forge'
```
Si ton service s'appelle autrement que `minecraft.service`, crée `/opt/minecraft/adc-update.conf` :
```bash
echo 'SERVICE_NAME="mon-service-minecraft"' | sudo tee /opt/minecraft/adc-update.conf
```

### C. Vérifier Java 25 (requis par Minecraft 26.3 / NeoForge 26.3)
```bash
java -version
```
Si tu n'es pas encore en **Java 25**, installe Eclipse Temurin 25 sur Debian 13 :
```bash
sudo apt-get update && sudo apt-get install -y wget apt-transport-https gpg
wget -qO - https://packages.adoptium.net/artifactory/api/gpg/key/public | sudo gpg --dearmor -o /etc/apt/trusted.gpg.d/adoptium.gpg
echo "deb https://packages.adoptium.net/artifactory/deb $(awk -F= '/^VERSION_CODENAME/{print$2}' /etc/os-release) main" | sudo tee /etc/apt/sources.list.d/adoptium.list
sudo apt-get update && sudo apt-get install -y temurin-25-jre
```

### D. Installer NeoForge 26.3.0.85 (si pas déjà fait dans `/opt/minecraft`)
```bash
cd /opt/minecraft
sudo wget https://maven.neoforged.net/releases/net/neoforged/neoforge/26.3.0.85/neoforge-26.3.0.85-installer.jar
sudo java -jar neoforge-26.3.0.85-installer.jar --installServer
```

---

## 2. Mettre à jour les mods ADC au quotidien (en SSH)

À chaque fois que tu publies une nouvelle version d'ADC (ou modifies le modpack), lance simplement en SSH :

```bash
sudo adc-update
```

Ce que fait la commande :
1. Arrête proprement le service `systemd`.
2. Sauvegarde `/opt/minecraft/mods` dans `/opt/minecraft/backups/mods-YYYYMMDD-HHMMSS/` (conserve les 5 dernières sauvegardes).
3. Au tout premier lancement, nettoie les anciens `.jar` non suivis pour éviter tout doublon ou mod client-only.
4. Télécharge uniquement les mods `both` + `server` (34 mods, 0 shader, 0 mod client) depuis `Veyxfreeze/adc-modpack` et supprime automatiquement les anciennes versions remplacées.
5. Préserve les permissions utilisateur de `/opt/minecraft` et redémarre le service.

### En cas de souci après une mise à jour (rollback instantané)
```bash
sudo adc-update --rollback
```
