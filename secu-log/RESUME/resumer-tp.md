# Sécurité logicielle — Résumé des TD et TP

Mise à jour du 20 décembre 2026. Ce résumé couvre les quatre travaux pratiques (Labs) du dépôt : méthode, commandes et vérifications, séparées des chapitres de cours (voir [resumer.md](resumer.md)). Les énoncés des Labs 2, 3 et 4 sont présents ; le Lab 1 n'a pas d'énoncé dans le dépôt, il est décrit d'après la solution de Mohamed Benalia. Les prédictions du Lab 4 sont déduites de la lecture du code et sont des ajouts pédagogiques à confirmer en exécutant le programme.

Règle de rendu commune aux Labs 2 à 4 : remettre un rapport à la fin de la séance, répondant à toutes les questions ; aucun dépôt n'est accepté après la séance ; nommer le fichier « Nom complet_ID_Lab No ».

## Lab 1 — Chiffrements classiques

D'après la solution déposée : pratiquer César (clé 3), Playfair et Vigenère avec CrypTool-Online, puis vérifier chaque résultat à la main (chiffrement d'un nom et d'un identifiant, déchiffrement de messages donnés, clés `KING`, `SUN` et `USTHB`). Vérifier à la main évite de se fier aveuglément à l'outil : comparer lettre par lettre au tableau de substitution ou au carré de Playfair.

## Lab 2 — DES avec CrypTool 2

**Objectif** : prendre en main CrypTool 2 (à télécharger sur cryptool.org) et pratiquer DES en modes ECB et CBC.

| Tâche | Données | À fournir |
| --- | --- | --- |
| Chiffrer en DES-ECB | Nom complet et identifiant ; clé `22 33 44 55 66 77 88 99` | Capture et texte chiffré |
| Chiffrer en DES-CBC | Nom complet et identifiant ; clé `01 02 03 04 05 06 07 08` ; IV `AA BB CC DD EE FF 00 11` ; au moins deux composants DES | Capture et texte chiffré |
| Déchiffrer en DES-CBC | Texte chiffré `68 B4 E3 0A 64 C5 34 F5` (hexadécimal) ; mêmes clé et IV ; deux composants DES | Capture et texte clair |

Points à retenir : la clé DES fait 8 octets saisis, dont 56 bits effectifs (voir Lecture 3) ; ECB chiffre chaque bloc indépendamment, alors que CBC combine chaque bloc clair par XOR avec le chiffré précédent (le vecteur d'initialisation joue ce rôle pour le premier bloc), donc le déchiffrement exige la même clé et le même IV ; l'entrée est un texte converti en octets, en pensant au bourrage du dernier bloc.

## Lab 3 — OWASP Juice Shop avec Docker

**Objectif** : installer l'application volontairement vulnérable Juice Shop de l'OWASP, réutilisée dans les labs suivants.

1. Installer Docker.
2. Récupérer l'image : `docker pull bkimminich/juice-shop`.
3. Lancer le conteneur : `docker run --rm -p 3000:3000 bkimminich/juice-shop`, puis ouvrir `http://localhost:3000`.
4. Créer un compte (Account, Login, Not yet a customer ?), puis se connecter avec ce compte.
5. Explorer l'application et trouver la page cachée du **score-board**.

`--rm` supprime le conteneur à son arrêt et `-p 3000:3000` publie le port du conteneur sur l'hôte. L'application contient des failles volontaires : à n'utiliser que dans ce cadre local.

## Lab 4 — Contrôle d'accès : PEP, PDP et politique XML

**Objectif** : étudier et modifier une application de contrôle d'accès qui sépare la décision (PDP) de l'application de la décision (PEP), avec des règles stockées dans un fichier XML. Les trois fichiers de l'archive :

| Fichier | Rôle |
| --- | --- |
| `app.py` | **PEP** (Policy Enforcement Point) : construit la requête XML d'autorisation (rôle, statut, ressource `patient-record`, action), l'envoie au PDP, applique la décision ; affiche le dossier patient si `Permit`, sinon `403 Forbidden` |
| `pdp.py` | **PDP** (Policy Decision Point) : lit `policy.xml`, évalue la requête, renvoie une réponse XML (`evaluate_request`, `build_response`) |
| `policy.xml` | Cible (`patient-record`) et règles : `AllowDoctorAccess` (médecin, lire et écrire), `AllowNurseWrite` (infirmier, écrire), `DenySuspended` (statut suspendu), algorithme `deny-overrides` |

### Tâche 1 — Comprendre

- La requête est créée dans `get_patient_record` (`app.py`) ; elle est évaluée dans `evaluate_request` (`pdp.py`).
- La décision par défaut est **Deny**. C'est une bonne valeur par défaut : ce qui n'est pas explicitement permis est refusé (refus par défaut).
- Si la ressource demandée ne correspond pas à la cible de la politique, le PDP renvoie **NotApplicable** (« Resource does not match policy target »).
- C'est le **PEP** (`app.py`) qui affiche le dossier ; le PDP ne fait que décider.
- La numérotation de l'énoncé saute la question 4.

### Tâche 2 — Prédire puis exécuter les trois tests

| Test | Rôle | Statut | Action | Décision prédite d'après le code | Règle déterminante |
| --- | --- | --- | --- | --- | --- |
| 1 | infirmier | actif | lecture | Deny | Aucune règle Permit ne correspond (l'infirmier n'a que l'écriture) : décision par défaut `DefaultDeny` |
| 2 | infirmier | actif | écriture | Permit | `AllowNurseWrite` |
| 3 | médecin | suspendu | lecture | Deny | `DenySuspended` (règle Deny qui l'emporte sur le Permit du médecin) |

À faire : remplir la colonne « décision réelle » après exécution et comparer.

### Tâche 3 — Ajouter des règles Deny

- Ajouter une règle refusant les comptes de statut **inactif**, la tester avec un médecin et un infirmier.
- Ajouter une règle refusant l'accès aux dossiers aux **médecins**, tester la lecture par un médecin actif et expliquer l'interaction avec son Permit.
- Question : comment garantir qu'un Deny l'emporte sur un Permit ? Dans le PDP fourni, une règle Deny dont la condition `AccountStatus` correspond au statut de la requête renvoie immédiatement Deny, avant la fin de l'évaluation des Permit, ce qui réalise un « deny-overrides » ; la même logique doit être étendue pour les règles Deny fondées sur le rôle, car le code actuel ne regarde que le statut de compte dans les règles Deny. À justifier dans le rapport : un refus explicite est plus sûr qu'une permission accidentelle.

### Tâche 4 — Cible de la politique

Changer la valeur `Resource` de la requête pour qu'elle ne corresponde pas à la cible. Le PDP renvoie **NotApplicable** ; le PEP, n'ayant pas reçu `Permit`, refuse l'accès (403). Justification : la politique ne s'applique pas à cette ressource, et le PEP doit refuser tout ce qui n'est pas explicitement permis.

## Révision active — Pratique

1. **Pourquoi ECB et CBC donnent-ils des chiffrés différents avec la même clé ?** CBC mélange chaque bloc clair avec le chiffré précédent et un IV ; ECB chiffre chaque bloc seul.
2. **Que faut-il pour déchiffrer en CBC ?** La même clé, le même IV et le bon mode, avec le bon nombre de composants DES.
3. **Pourquoi `--rm` dans la commande de Juice Shop ?** Le conteneur est supprimé à l'arrêt, sans résidu.
4. **Quelle est la différence entre PEP et PDP ?** Le PDP décide à partir de la politique ; le PEP construit la requête et applique la décision.
5. **Pourquoi une politique doit-elle refuser par défaut ?** Une requête non prévue ne doit pas être permise par oubli.
6. **Que renvoie le PDP quand la ressource ne correspond pas à la cible ?** NotApplicable, que le PEP traite comme un refus.
