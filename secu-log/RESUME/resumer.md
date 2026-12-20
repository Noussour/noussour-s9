# Sécurité logicielle — Résumé des cours

Mise à jour du 20 décembre 2026. Les supports disponibles couvrent cryptographie symétrique classique, chiffrements par blocs, DES, modes opératoires, authentification (Lecture 5) et contrôle d'accès (Lecture 6). Les fichiers Lecture 1 et Lecture 4 sont des présentations PowerPoint anciennes dont l'extraction textuelle locale est partielle ; les éléments ci-dessous se limitent aux informations effectivement lisibles. Compléter ce résumé après lecture visuelle de ces deux présentations. Les Lectures 5 et 6 sont au format PowerPoint récent et sont résumées à partir de leur texte.

## Lecture 1 — Présentation à relire

Le fichier `Lecture 1.ppt` est bien inventorié, mais son contenu textuel n'est pas accessible avec le lecteur local disponible. Je n'en déduis donc pas son thème ni ses définitions ; ce chapitre reste à compléter après lecture des diapositives.

## Lecture 2 — Chiffrement classique et chiffrements symétriques

### Modèle et sécurité

Un chiffrement symétrique utilise une clé secrète partagée par l'émetteur et le destinataire. Deux besoins sont essentiels : un algorithme robuste et une distribution/conservation sûre de la clé. Les systèmes peuvent se distinguer par le type d'opération (substitution ou transposition), le nombre de clés (symétrique ou asymétrique) et le traitement des données (bloc ou flot).

La cryptanalyse cherche à retrouver le texte clair ou une clé en exploitant une faiblesse ; la recherche exhaustive essaie les clés possibles. La sécurité inconditionnelle ne dépend pas du temps disponible de l'adversaire ; la sécurité calculatoire rend l'attaque trop coûteuse ou trop lente au regard de la valeur et de la durée de vie de l'information. Une clé longue ne compense pas une implémentation défectueuse ni une mauvaise gestion des clés.

### Substitution et transposition

Une substitution remplace des symboles ; une transposition permute leurs positions. Le chiffre de César décale chaque lettre modulo 26 :

```text
E_k(p) = (p + k) mod 26       D_k(c) = (c − k) mod 26
```

Le petit espace de clés (25 décalages non nuls) permet de tester chaque clé. Un chiffrement monoalphabétique permet une permutation parmi 26 lettres, mais conserve des fréquences utiles à l'analyse. Playfair chiffre des digrammes dans une matrice 5×5. Hill chiffre des blocs au moyen de transformations matricielles modulo 26 ; la matrice doit être inversible modulo 26 pour pouvoir déchiffrer. Ces exemples historiques ne doivent pas servir à protéger des données modernes.

Vigenère change le décalage selon les lettres d'une clé répétée ; la répétition peut révéler des périodes et des fréquences. Le masque jetable n'est parfaitement secret que si la clé est véritablement aléatoire, aussi longue que le message, gardée secrète et jamais réutilisée. Générer et distribuer ces clés limite son usage pratique. Une transposition en rail fence ou par colonnes réordonne les lettres sans les remplacer.

## Lecture 3 — Chiffres par blocs et DES

![Structure simplifiée du DES](figures/secu-des.png)

### Structure de Feistel

Un chiffre par blocs transforme un bloc de taille fixe sous une clé ; les données plus longues sont traitées selon un mode d'opération. Dans un réseau de Feistel, le bloc est séparé en deux moitiés et subit plusieurs rondes. Une forme usuelle est :

```text
Lᵢ = Rᵢ₋₁
Rᵢ = Lᵢ₋₁ XOR F(Rᵢ₋₁, Kᵢ)
```

Les sous-clés viennent d'un ordonnancement de clé. Le déchiffrement réutilise la structure avec l'ordre inverse des sous-clés. Le choix de la fonction F, du nombre de rondes et de l'ordonnancement affecte la résistance ; l'effet avalanche souhaite qu'un petit changement d'entrée modifie beaucoup de bits de sortie.

### DES

DES est un chiffre symétrique par blocs de 64 bits, construit sur 16 rondes de Feistel. Bien que la clé soit stockée sur 64 bits, 8 bits sont des bits de parité et la longueur effective est 56 bits. À chaque ronde, la moitié droite est étendue de 32 à 48 bits, combinée par XOR avec une sous-clé de 48 bits, transformée par huit S-boxes (6 bits en entrée, 4 en sortie) puis permutée. L'ordonnancement produit seize sous-clés de 48 bits depuis la clé utile de 56 bits.

Les permutations initiale et finale encadrent le calcul. La faiblesse pratique majeure de DES est sa clé effective trop courte contre la recherche exhaustive moderne : DES n'est pas un choix de chiffrement actuel. Triple DES a été une transition historique ; AES est le standard moderne couramment étudié, avec paramètres et usages à vérifier selon le contexte.

Les attaques par mesure de temps observent les différences de durée d'exécution pour inférer des secrets. Le comportement d'une implémentation et ses fuites peuvent fragiliser même un algorithme mathématiquement solide ; utiliser des bibliothèques reconnues et constantes en temps pour les opérations sensibles.

## Lecture 4 — Modes d'opération : éléments vérifiables

Les fragments textuels du fichier mentionnent CTR, la génération d'un flot à partir du chiffrement de valeurs de compteur distinctes, le XOR avec le bloc clair, ainsi que le bourrage du dernier bloc et le vol de texte chiffré. Les modes servent à appliquer un chiffre par blocs à des messages plus longs ; chaque mode a ses règles de sécurité et de parallélisme. En CTR, un compteur ne doit jamais être réutilisé avec la même clé, car le flot serait répété. Le bourrage doit être défini sans ambiguïté et validé au déchiffrement. Ces notes ne reconstituent pas toutes les diapositives de cette présentation.

## Lecture 5 — Authentification

L'**authentification d'un utilisateur** détermine si un utilisateur, une application ou un processus agissant pour son compte est bien ce ou celui qu'il prétend être. Elle contrôle l'accès en comparant des justificatifs à une base d'utilisateurs autorisés ou à un serveur d'authentification, et ne laisse accéder aux ressources protégées que les utilisateurs (ou processus) authentifiés. Elle diffère de l'**authentification de message**, qui permet à des parties de vérifier que le contenu reçu n'a pas été modifié et que sa source est authentique.

### Principes

| Notion | Définition |
| --- | --- |
| Identité numérique | Représentation unique d'un sujet dans une transaction en ligne : un ou plusieurs attributs qui le décrivent dans un contexte donné, sans l'identifier forcément dans tous les contextes |
| Vérification d'identité (identity proofing) | Établir qu'un sujet est bien celui qu'il prétend être, avec un niveau de certitude donné, en collectant, validant et vérifiant des informations sur la personne |
| Authentification numérique | Déterminer la validité d'un ou plusieurs authentifiants utilisés pour revendiquer une identité numérique |

Une authentification réussie établit que le sujet contrôle les technologies d'authentification et donne une assurance, fondée sur le risque, qu'il s'agit du même sujet que lors des accès précédents. Les diapositives sur les moyens d'authentification des utilisateurs (tableau tiré du manuel) sont des images : leur texte n'est pas extractible ici et n'est donc pas reproduit.

### Authentification mutuelle et attaques par rejeu

L'**authentification mutuelle** regroupe des protocoles où les parties se convainquent mutuellement de leur identité et échangent des clés de session.

Trois formes de **rejeu** : (1) l'adversaire copie un message et le rejoue plus tard ; (2) il rejoue un message horodaté dans sa fenêtre de validité ; (3) il rejoue un message horodaté dans sa fenêtre de validité et supprime l'original, ce qui empêche de détecter la répétition.

| Contre-mesure | Principe | Limite |
| --- | --- | --- |
| Numéro de séquence | Un message n'est accepté que si son numéro est dans l'ordre | Chaque partie doit mémoriser le dernier numéro de chaque interlocuteur ; peu utilisé pour l'authentification et l'échange de clés à cause de ce coût |
| Horodatage | Un message est frais s'il porte une heure assez proche de l'heure locale | Exige des horloges synchronisées |
| Défi et réponse | A envoie un nonce à B, qui doit le renvoyer correctement dans sa réponse | — |

### Protocole de Needham et Schroeder

Protocole de distribution d'une clé secrète avec un centre de distribution de clés (KDC) : A partage la clé Ka avec le KDC, B partage Kb avec le KDC, et le but est de distribuer en sécurité une clé de session Ks à A et B.

```text
1. A   → KDC : IDA || IDB || N1
2. KDC → A   : E(Ka, [Ks || IDB || N1 || E(Kb, [Ks || IDA])])
3. A   → B   : E(Kb, [Ks || IDA])
4. B   → A   : E(Ks, N2)
5. A   → B   : E(Ks, f(N2))
```

`f()` est une fonction qui modifie le nonce N2 (le diaporama la décrit comme une fonction générique). Le nonce N1 relie la réponse à la requête de A ; le défi N2 et sa réponse `f(N2)` prouvent à B que A détient bien Ks.

## Lecture 6 — Contrôle d'accès

Le contrôle d'accès détermine quelles entités peuvent utiliser quelles ressources et quelles opérations elles peuvent effectuer (lire, modifier, y compris indirectement quand un utilisateur lance un programme qui agit en son nom).

### Vocabulaire et distinctions

| Terme | Sens |
| --- | --- |
| Utilisateur | Entité externe, souvent une personne |
| Principal | Identité de sécurité interne reconnue par le système, avec ses droits |
| Sujet | Processus ou programme actif qui demande des opérations |
| Objet | Ressource sur laquelle porte l'opération : fichier, enregistrement, périphérique, service |

Un utilisateur peut avoir plusieurs principaux (projets, rôles, contextes), chacun avec des droits différents : on distingue ainsi les responsabilités d'une même personne.

La **politique de sécurité** dit ce qui est permis et interdit ; le **modèle de sécurité** en donne une représentation systématique ou formelle pour raisonner ; le **mécanisme de contrôle d'accès** l'applique. Exemple : « seuls les responsables désignés approuvent une transaction » est une politique.

### Les trois paradigmes

| Paradigme | Idée centrale |
| --- | --- |
| DAC | Le propriétaire décide et peut accorder ou déléguer l'accès |
| MAC | Règles administrées de façon centrale, que les utilisateurs ne peuvent pas changer librement |
| RBAC | Les rôles de l'organisation font l'intermédiaire entre utilisateurs et permissions |

### MAC, ordres partiels et treillis

En **MAC**, l'accès dépend de la sensibilité de l'information : les objets portent des étiquettes de sécurité, les sujets des habilitations ; le système compare la classe du sujet à l'étiquette de l'objet ; ni les utilisateurs ni les propriétaires ne décident seuls de la politique obligatoire ; les flux d'information suivent un treillis sous-jacent. Exemple de classification : TOP SECRET, SECRET, CONFIDENTIAL, UNCLASSIFIED.

Un ensemble S muni d'une relation R est **partiellement ordonné** si R est **réflexive** (a R a), **antisymétrique** (a R b et b R a donnent a = b) et **transitive** (a R b et b R c donnent a R c). Un **treillis** est un ensemble partiellement ordonné où toute paire d'éléments a une **borne supérieure** (a ∨ b, le plus petit élément supérieur ou égal aux deux) et une **borne inférieure** (a ∧ b, le plus grand élément inférieur ou égal aux deux). Pour les sous-ensembles ordonnés par inclusion, la borne supérieure est l'union et la borne inférieure l'intersection : {a,b} ∨ {b,c} = {a,b,c} et {a,b} ∧ {b,c} = {b}.

### DAC et matrice d'accès

Les modèles à treillis supposent un état de protection plutôt statique ; les systèmes DAC peuvent avoir des états de protection non bornés, car les permissions peuvent être accordées, transférées et révoquées. La propriété des ressources et le contrôle individuel de la propagation des droits sont centraux.

Trois abstractions : **sujets** (utilisateurs, hôtes, programmes, processus), **objets** (fichiers, serveurs d'impression, bases de données) et **droits d'accès** (lire, écrire, exécuter, ajouter, posséder). La **matrice d'accès** A relie sujets S, objets O et droits R : A[s,o] est l'ensemble des droits du sujet s sur l'objet o, par exemple A[Sujet 1, Fichier 1] = {lire, écrire} ; une case vide signifie aucun droit. Un instantané de la matrice est un **état de protection** ; les commandes (créer ou détruire sujets et objets, accorder ou révoquer des droits) sont des fonctions de transition, et un schéma d'autorisation précise quelles transformations sont permises, ce qui permet d'étudier le système de façon statique (droits actuels) et dynamique (états futurs possibles).

La matrice est creuse (la plupart des sujets n'accèdent pas à la plupart des objets), donc on ne stocke que les entrées non vides, selon deux vues complémentaires :

| Vue | Structure | Correspond à | Répond à | Atouts | Limites |
| --- | --- | --- | --- | --- | --- |
| Par ressource | Liste de contrôle d'accès (ACL) | Une colonne | Qui peut accéder à cet objet, avec quels droits ? | Lister les sujets autorisés, modifier ou révoquer l'accès à une ressource | Lister toutes les ressources d'un sujet oblige à parcourir beaucoup d'ACL ; supprimer un compte peut en toucher beaucoup |
| Par sujet | Liste de capacités | Une ligne | Quelles ressources ce sujet peut-il atteindre ? | Parcourir une seule liste donne ses ressources | Trouver tous les sujets d'un objet oblige à parcourir toutes les listes ; retirer une ressource ou révoquer demande de nombreuses mises à jour |

### RBAC

Les permissions sont attribuées à des **rôles**, qui regroupent les opérations de leurs responsabilités ; les utilisateurs reçoivent des rôles ; la décision dépend de l'appartenance à un rôle. Avantages : simplicité d'administration (les affectations utilisateur-rôle changent plus souvent que les permissions d'une fonction stable), adéquation à l'organisation, passage à l'échelle (on gère l'appartenance aux rôles, pas une liste par utilisateur).

Éléments : utilisateurs, rôles, ressources ou objets, opérations (lire, ajouter, écrire) et permissions (autorisations requises pour des opérations sur des objets). Les affectations utilisateur-rôle et permission-rôle sont de type plusieurs à plusieurs.

## Révision active

1. **Cryptanalyse et force brute ?** La cryptanalyse exploite une propriété ou fuite ; la force brute teste les clés.
2. **Pourquoi César est-il faible ?** Son espace de clés est minuscule et les fréquences restent visibles.
3. **Quelles hypothèses rendent le masque jetable parfaitement secret ?** Clé uniforme et aléatoire, aussi longue que le message, secrète et utilisée une seule fois.
4. **Quelle taille de clé DES effective ?** 56 bits, malgré 64 bits stockés.
5. **Pourquoi les S-boxes sont-elles importantes dans DES ?** Elles réalisent la substitution non linéaire des rondes.
6. **Que mesure une attaque temporelle ?** La durée d'exécution qui peut dépendre du secret traité.
7. **Pourquoi ne pas réutiliser un compteur CTR avec la même clé ?** Le même flot chiffré serait XORé avec deux textes clairs et révélerait leur relation.
8. **Quelle différence entre authentification d'utilisateur et de message ?** La première vérifie qui est le sujet ; la seconde vérifie que le contenu n'a pas été modifié et que sa source est authentique.
9. **Comment se protéger d'un rejeu ?** Numéros de séquence, horodatages (horloges synchronisées) ou défi et réponse avec un nonce.
10. **Quelle différence entre ACL et liste de capacités ?** L'ACL est la colonne d'un objet (qui peut y accéder), la liste de capacités est la ligne d'un sujet (ce qu'il peut atteindre).
11. **Qu'ajoute RBAC à DAC et MAC ?** Les rôles s'intercalent entre utilisateurs et permissions, ce qui simplifie l'administration à grande échelle.
12. **Que signifie « treillis » en MAC ?** Un ensemble partiellement ordonné de classes où toute paire a une borne supérieure et une borne inférieure ; il encadre les flux d'information.

Sources : `COURS/Lecture 1.ppt`, `Lecture 2.pptx`, `Lecture 3.pptx`, `Lecture 4.ppt`, `Lecture 5.pptx` et `Lecture 6.pptx`. Les fragments récupérables de Lecture 1 ne permettent pas d'en résumer fidèlement le contenu. Lecture 4 est résumée seulement sur CTR et bourrage. Dans Lecture 5, les diapositives sur les moyens d'authentification sont des images sans texte extractible.
