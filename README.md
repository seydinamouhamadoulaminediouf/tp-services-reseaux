# Services Réseaux Avancés : rapport de TP

L3 GLSI · DGI-ESP · 2026-2027 · Enseignant : Dr GUEYE

**Auteur :** Seydina Mouhamadou Lamine DIOUF

## Contenu du dépôt

| Dossier / fichier | Description |
|---|---|
| [Rapport - Services reseaux avances.md](Rapport%20-%20Services%20reseaux%20avances.md) | Rapport des TP 1 à 7 (Services Réseaux Avancés) |
| [`images/`](images) | Captures d'écran du rapport |
| [`tp-smarttech/`](tp-smarttech) | TP SmartTech : configurations, scripts, tests et rapport PDF |

## Rapport Services Réseaux Avancés

Le rapport complet est dans le fichier [Rapport - Services reseaux avances.md](Rapport%20-%20Services%20reseaux%20avances.md). Les captures d'écran sont dans le dossier `images/`.

| TP | Sujet |
|---|---|
| [TP 1](Rapport%20-%20Services%20reseaux%20avances.md#tp-1--mise-en-place-du-protocole-ssh) | Mise en place du protocole SSH |
| [TP 2](Rapport%20-%20Services%20reseaux%20avances.md#tp-2--configuration-et-utilisation-de-remote-desktop-protocol-rdp) | Configuration et Utilisation de Remote Desktop Protocol (RDP) |
| [TP 3](Rapport%20-%20Services%20reseaux%20avances.md#tp-3--configuration-et-utilisation-de-vnc-et-novnc) | Configuration et Utilisation de VNC et NoVNC |
| [TP 4](Rapport%20-%20Services%20reseaux%20avances.md#tp-4--mise-en-place-dun-accès-novnc-pour-le-contrôle-à-distance-via-un-navigateur-web) | Mise en Place d'un Accès noVNC pour le Contrôle à Distance via un Navigateur Web |
| [TP 5](Rapport%20-%20Services%20reseaux%20avances.md#tp-5--mise-en-place-dun-serveur-dhcp-avec-kea-et-mariadb) | Mise en place d'un serveur DHCP avec Kea et MariaDB |
| [TP 6](Rapport%20-%20Services%20reseaux%20avances.md#tp-6--mise-en-place-dun-serveur-dns-avec-bind9) | Mise en place d'un serveur DNS avec BIND9 |
| [TP 7](Rapport%20-%20Services%20reseaux%20avances.md#tp-7--partage-de-fichiers-avec-smbcifs-et-samba) | Partage de fichiers avec SMB/CIFS et Samba |

### Environnement de travail

| Machine | Détails |
|---|---|
| Serveur | VM Ubuntu 26.04 LTS sous VirtualBox (`lamined-VirtualBox`), utilisateur `lamined`, réseau en pont |
| Client | Poste Windows (PowerShell 5.1), adresse 192.168.1.5 |

L'adresse du serveur est attribuée par DHCP : 192.168.1.10 dans le TP 1, 192.168.1.14 dans les TP suivants. Le TP 5 utilise en plus un réseau interne 192.168.10.0/24 (interface `enp0s8` du serveur : 192.168.10.1).

## TP SmartTech

Le TP SmartTech se trouve dans le dossier [`tp-smarttech/`](tp-smarttech).

- [README du TP SmartTech](tp-smarttech/README.md)
- [Rapport PDF](tp-smarttech/docs) (dossier `docs/`)
- Configurations : [`config/`](tp-smarttech/config)
- Scripts : [`scripts/`](tp-smarttech/scripts)
- Tests : [`tests/`](tp-smarttech/tests)