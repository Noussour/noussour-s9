# Sécurité logicielle — Résumé des cours

Mise à jour du 3 décembre 2026. Les supports disponibles couvrent cryptographie symétrique classique, chiffrements par blocs, DES et modes opératoires. Les fichiers Lecture 1 et Lecture 4 sont des présentations PowerPoint anciennes dont l'extraction textuelle locale est partielle ; les éléments ci-dessous se limitent aux informations effectivement lisibles. Compléter ce résumé après lecture visuelle de ces deux présentations.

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

## Révision active

1. **Cryptanalyse et force brute ?** La cryptanalyse exploite une propriété ou fuite ; la force brute teste les clés.
2. **Pourquoi César est-il faible ?** Son espace de clés est minuscule et les fréquences restent visibles.
3. **Quelles hypothèses rendent le masque jetable parfaitement secret ?** Clé uniforme et aléatoire, aussi longue que le message, secrète et utilisée une seule fois.
4. **Quelle taille de clé DES effective ?** 56 bits, malgré 64 bits stockés.
5. **Pourquoi les S-boxes sont-elles importantes dans DES ?** Elles réalisent la substitution non linéaire des rondes.
6. **Que mesure une attaque temporelle ?** La durée d'exécution qui peut dépendre du secret traité.
7. **Pourquoi ne pas réutiliser un compteur CTR avec la même clé ?** Le même flot chiffré serait XORé avec deux textes clairs et révélerait leur relation.

Sources : `COURS/Lecture 1.ppt`, `Lecture 2.pptx`, `Lecture 3.pptx`, `Lecture 4.ppt`. Les fragments récupérables de Lecture 1 ne permettent pas d'en résumer fidèlement le contenu. Lecture 4 est résumée seulement sur CTR et bourrage, éléments dont le texte est extractible.
