# TP4 : Smart Campus

<p class="subtitle">Interfaces XML et programmation Java sous Android</p>
<p class="meta"><b>Mohamed Benalia</b> · Développement mobile · S9</p>

## 1. Le projet

Projet **SmartCampus**, package `com.example.smartcampus`, écrit en Java. L'application a deux écrans : `MainActivity` (accueil) et `EditProfile` (modification du profil).

| Fichier | Rôle |
|---|---|
| `drawable/bg_header.xml`, `drawable/bg_card.xml` | Arrière-plans donnés dans l'énoncé |
| `mipmap-xxhdpi/profile.png` | Photo de profil (avatar dessiné pour le TP) |
| `layout/activity_main.xml` | Page d'accueil |
| `layout/activity_edit_profile.xml` | Formulaire de modification |
| `MainActivity.java`, `EditProfile.java` | Programmation des deux écrans |
| `SmartCampusTest.java` | 10 tests des deux écrans |

## 2. Interface 1 : page d'accueil

| Étape | Réalisation |
|---|---|
| 3. Structure | `ScrollView` contenant un `LinearLayout` vertical |
| 4. En-tête | `FrameLayout` de 190dp avec `bg_header`, trois `TextView`, photo placée en haut à droite avec `layout_gravity` |
| 5. Carte du profil | `LinearLayout` avec `bg_card`, `RelativeLayout` pour la photo et les quatre informations, bouton « Modifier mon profil » |
| 6. Mon activité | `GridLayout` à 3 colonnes : 06, 15.5 et 02 |
| 7. Mes cours | `GridLayout` à 2 colonnes, 6 boutons de 85dp de couleurs différentes |
| 8. Notes | Bouton `match_parent`, 55dp, `#4F46E5`, texte blanc de 16sp |

Pour l'étape 7, les quatre premiers boutons (`btnRobotique`, `btnIA`, `btnReseaux`, `btnCloud`) se partagent la largeur grâce à `layout_columnWeight="1"`. Les deux cours ajoutés, Développement mobile et Sécurité logicielle, occupent une ligne entière grâce à `layout_columnSpan="2"`.

<figure><img class="ecran" src="captures/01_accueil.png"><figcaption>Figure 1 : page d'accueil complète</figcaption></figure>

## 3. Interface 2 : modification du profil

Un `ScrollView` contient la photo et son bouton, les trois `EditText`, le `RadioGroup` de la spécialité (4 choix), celui du niveau (2 choix) et le bouton « Enregistrer ».

<figure><div class="deux"><img src="captures/02_edit_profile.png"><img src="captures/03_edit_rempli.png"></div><figcaption>Figure 2 : le formulaire à l'ouverture (à gauche) et après modification (à droite). Le carré vert est la photo utilisée par le test.</figcaption></figure>

## 4. Programmation Java

### Partie A : MainActivity

1. Les composants sont récupérés avec `findViewById()`.
2. « Modifier mon profil » ouvre `EditProfile` avec `startActivityForResult()`. L'`Intent` transporte `nom`, `matricule`, `email`, `specialite`, `niveau` et `image`.
3. `onActivityResult()` vérifie `RESULT_OK`, lit les nouvelles valeurs et met à jour l'écran : message de bienvenue, carte et les deux photos.

### Partie B : EditProfile

| Étape | Réalisation |
|---|---|
| 1 et 2 | Composants initialisés, champs remplis avec les valeurs reçues |
| 3 et 4 | Le bouton radio de la spécialité et celui du niveau sont cochés |
| 5 | La photo existante est affichée |
| 6 et 7 | `ACTION_OPEN_DOCUMENT`, puis `takePersistableUriPermission()` et affichage |
| 8 à 10 | Champs obligatoires, spécialité et niveau vérifiés, avec un `Toast` en cas d'oubli |
| 11 | Résultat envoyé avec `setResult(RESULT_OK, resultat)`, puis `finish()` |

L'énoncé ne donne pas le code de l'étape 11. Voici le mien :

<pre class="term">Intent resultat = new Intent();
resultat.putExtra("nom", nom);
resultat.putExtra("matricule", matricule);
resultat.putExtra("email", email);
resultat.putExtra("specialite", specialite);
resultat.putExtra("niveau", niveau);
resultat.putExtra("image", imageUri != null ? imageUri.toString() : "");
setResult(Activity.RESULT_OK, resultat);
finish();</pre>

<figure><img class="ecran" style="width:38mm" src="captures/04_accueil_modifie.png"><figcaption>Figure 3 : l'accueil après l'enregistrement</figcaption></figure>

## 5. Remarques

- **Niveau de départ.** Le profil affiche « Ingenieur 2 », mais le formulaire propose seulement Licence et Master 2. Aucun niveau n'est donc coché à la première ouverture : il faut en choisir un avant d'enregistrer.
- **Rotation de l'écran.** J'ai ajouté `onSaveInstanceState()` dans les deux activités. Sans cela, tourner le téléphone effacerait le profil modifié ou la photo choisie.
- **Profil non sauvegardé.** Les modifications disparaissent quand on ferme l'application. L'énoncé ne demande pas de base de données.
- **Boutons des cours et des notes.** Ils n'ont pas d'action, car l'énoncé n'en demande pas.

## 6. Compilation et tests

Le projet compile avec `gradlew assembleDebug` et produit `app-debug.apk`. Les tests se lancent avec `gradlew testDebugUnitTest`. Ils exécutent le vrai code des activités sur le PC avec **Robolectric** (Android 14). Les captures de ce rapport sont dessinées pendant ces tests.

@term logs/tests.txt | Résultat réel des tests

| Vérifié | Par quel test |
|---|---|
| Profil par défaut, hauteurs de 85dp et 55dp | `accueil_afficheLeProfilParDefaut` |
| Valeurs envoyées à EditProfile | `modifier_envoieLesValeursAEditProfile` |
| Champs vides, spécialité ou niveau manquant | `champsVides_refuses`, `specialiteManquante_refusee`, `niveauManquant_refuse` |
| Les 8 combinaisons spécialité et niveau | `tousLesChoix_relusEtRenvoyes` |
| Choix, annulation et rotation avec une photo | `photo_choisie...`, `choixPhotoAnnule_...` |
| Aller-retour complet, retour sans enregistrer | `allerRetour_...`, `retourSansEnregistrer_...` |

> **Non vérifié :** l'application n'a pas été lancée sur un émulateur ni sur un téléphone, faute de mémoire et d'espace disque. Le sélecteur de photos d'Android est donc remplacé par une réponse simulée dans les tests.
