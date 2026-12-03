# Méthodes formelles pour le génie logiciel — transcription des quatre chapitres

Dr MEKAHLIA Fatma Zohra · USTHB · 5e année Software Engineering

Lecture des supports dans la session Edge autorisée le 3 novembre 2026.

155 diapositives : 52 + 32 + 29 + 42. Le texte de chaque page est conservé ; les éléments visuels manquants dans la couche texte sont transcrits séparément et accompagnés de captures. Les notes de correction sont explicitement distinguées du support.

# Chapitre 1 — Introduction aux méthodes formelles

Support : Chapter 01_Introduction to Formal Methods - MFGL Mekahlia.pdf
Source : https://drive.google.com/file/d/1iWXYgF6gB52RN5QQfW-Qs4SzJJMboIfo/view?usp=classroom_web&authuser=0
Nombre de diapositives : 52

Le bloc « Texte du support » conserve la formulation de la diapositive. Les puces de police ont été remplacées par • et les notifications du lecteur ont été retirées. Les blocs complémentaires rendent les images/formules en texte ; les notes pédagogiques sont signalées séparément.

## Diapositive 1

**Texte du support :**

```text
UNIVERSITY OF SCIENCE AND TECHNOLOGY HOUARI BOUMEDIENE
FACULTY OF COMPUTER SCIENCE
Course
Méthodes formelles pour GL
ING 5 en Soft.Eng
Dr MEKAHLIA Fatma Zohra
Associate Professor
Laboratoire de Modélisation, Vérification et Evaluation des Performances des systèmes
complexes (MOVEP)
Bureau 123
1
,,
Chapter 1:
Introduction to Formal Methods
```

## Diapositive 2

**Texte du support :**

```text
INTRODUCTION AUX MÉTHODES FORMELLES
POUR LE GÉNIE LOGICIEL
Partons d'un exemple simple:
• Imaginons que nous devons développer une petite
application permettant de réserver des billets de
train. L'application doit permettre à un
utilisateur de:
- Consulter les billets disponibles,
- Réserver un billet,
- Annuler une réservation.
• Avant de commencer à programmer, il faut
penser a quoi ? 2
,,
Dr. F. MEKAHLIA
```

## Diapositive 3

**Texte du support :**

```text
INTRODUCTION AUX MÉTHODES FORMELLES
POUR LE GÉNIE LOGICIEL
• Que doit faire exactement l'application ?
• Peut-on réserver deux fois le même billet ?
• Que se passe-t-il si deux utilisateurs tentent de
réserver simultanément le dernier billet
disponible ?
• Comment savoir si le programme fonctionne
correctement ?
• Peut-on garantir que le système ne produira
jamais une réservation incorrecte ?
3
,,
Dr. F. MEKAHLIA
```

## Diapositive 4

**Texte du support :**

```text
INTRODUCTION AUX MÉTHODES FORMELLES
POUR LE GÉNIE LOGICIEL
• Les deux premières questions concernent les
besoins et les fonctionnalités.
• Les dernières nous conduisent vers un problème
plus général : comment vérifier la correction
d'un logiciel ?
• Supposons que le développeur programme
l'application, puis réalise dix tests. Les dix tests
réussissent..... Peut-on conclure que le
logiciel est correct ?
4
,,
Dr. F. MEKAHLIA
```

## Diapositive 5

**Texte du support :**

```text
INTRODUCTION AUX MÉTHODES FORMELLES
POUR LE GÉNIE LOGICIEL
• Pas nécessairement !!!!!
• Les tests peuvent avoir oublié certaines
situations, par exemple deux réservations
simultanées, une annulation tardive ou une
interruption pendant la réservation.
• Le logiciel peut donc réussir tous les tests
réalisés tout en présentant encore des défauts.
• C'est le problème fondamental auquel nous
allons nous intéresser. 5
,,
Dr. F. MEKAHLIA
```

## Diapositive 6

**Texte du support :**

```text
INTRODUCTION AUX MÉTHODES FORMELLES
POUR LE GÉNIE LOGICIEL
• “ Program testing can be used to show the presence of
bugs, but never show their absence ” ... Edsger W.
Dijkstra
• « Beware of bugs in the above code; I have only
proved it correct, not tried it. »...Donald E.
Knuth
6
,,
Dr. F. MEKAHLIA
```

## Diapositive 7

**Texte du support :**

```text
INTRODUCTION AUX MÉTHODES FORMELLES
POUR LE GÉNIE LOGICIEL
• Loi de Murphy: « Tout ce qui est susceptible de
mal tourner tournera nécessairement mal. »
« S'il existe au moins deux façons de faire quelque
chose et qu'au moins l'une de ces façons
peut entraîner une catastrophe, il se trouvera
forcément quelqu'un quelque part pour emprunter
cette voie. »
Edward A. Murphy Jr
7
,,
Dr. F. MEKAHLIA
```

## Diapositive 8

**Texte du support :**

```text
INTRODUCTION AUX MÉTHODES FORMELLES
POUR LE GÉNIE LOGICIEL
• 60 à 80% du coût total est la maintenance.
• 20 fois plus cher de gérer un bug en production
plutôt qu’en conception.
• Les techniques classiques de Vérification sont :
● La simulation
● Le test
• Inconvénients :
● Ne garantissent pas l’exhaustivité de la
vérification
● Sont encore très manuelles, donc très
coûteuses.
8
,,
Dr. F. MEKAHLIA
```

## Diapositive 9

**Texte du support :**

```text
TROIS NOTIONS À DISTINGUER : TEST,
VÉRIFICATION ET VALIDATION
Test logiciel
• Un test consiste généralement à exécuter un
logiciel dans des conditions données, à observer
son résultat et à le comparer au résultat attendu.
• Le test permet de vérifier le comportement du
programme pour ce scénario précis.
• Attention : un test réussi signifie que le résultat
observé est conforme au résultat attendu dans les
conditions du test. Il ne prouve pas que tous les
autres scénarios fonctionneront correctement.
9
,,
Dr. F. MEKAHLIA
```

## Diapositive 10

**Texte du support :**

```text
TROIS NOTIONS À DISTINGUER : TEST, VÉRIFICATION
ET VALIDATION
La vérification
• La vérification cherche à déterminer si le système respecte
les exigences ou la spécification qui lui est applicable.
• La question centrale est : « Construisons-nous
correctement le système par rapport à ce qui a été
spécifié ? »
• Dans notre application de réservation, la spécification peut
imposer la règle suivante :
• « Un billet déjà réservé ne doit pas être attribué à un autre
utilisateur. »
• La vérification cherche à déterminer si le système respecte
cette règle.
• Elle peut s'appuyer sur des revues, des analyses statiques,
des tests ou des méthodes formelles. Ces techniques
n'apportent pas toutes le même type de garantie. 10,,
Dr. F. MEKAHLIA
```

## Diapositive 11

**Texte du support :**

```text
TROIS NOTIONS À DISTINGUER : TEST,
VÉRIFICATION ET VALIDATION
La validation
• La validation cherche à déterminer si le système
développé répond réellement aux besoins de ses
utilisateurs.
• La question centrale est : « Construisons-nous le bon
système ? »
• Supposons que l'application respecte parfaitement sa
spécification, mais que cette spécification ne prévoit pas la
possibilité de modifier une réservation, alors que cette
fonctionnalité est indispensable aux utilisateurs.
• Le logiciel peut être conforme à sa spécification tout en
étant inadapté au besoin réel.
• La validation doit donc vérifier l'adéquation du système
aux besoins attendus.
11,,
Dr. F. MEKAHLIA
```

## Diapositive 12

**Texte du support :**

```text
TABLEAU COMPARATIF
Activité Question principale Exemple
Test Quel résultat obtient- on pour ce scénario ?
Réserver un billet
disponible
Vérification Le système respecte-t- il sa spécification ?
Un billet réservé ne
peut pas être attribué
une deuxième fois
Validation Le système répond-il
au besoin réel ?
Les utilisateurs
peuvent-ils accomplir
les opérations
nécessaires ?
12,,
Dr. F. MEKAHLIA
```

## Diapositive 13

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Une méthode formelle est une approche qui utilise des
concepts mathématiques et des langages formels pour
décrire, analyser ou vérifier un système logiciel.
• Les méthodes formelles sont des techniques alternatives,
fondées sur des bases mathématiques, permettant la
spécification et le développement de systèmes, ainsi que la
vérification automatique de propriétés.
• Un éventail de langages et de techniques formels existe
pour traiter différents types de propriétés à différents
niveaux de développement des systèmes.
• Avantage : non ambiguïté des mathématiques !
13,,
Dr. F. MEKAHLIA
```

## Diapositive 14

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Les méthodes formelles en informatique sont des
techniques rigoureuses basées sur la logique
mathématique pour concevoir, spécifier, développer
et vérifier des systèmes logiciels et matériels.
14,,
Dr. F. MEKAHLIA
```

## Diapositive 15

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Selon la méthode utilisée, elle peut servir à :
• préciser les exigences ;
• décrire le comportement d'un système ;
• exprimer des propriétés à respecter ;
• démontrer qu'un programme satisfait certaines
conditions ;
• explorer automatiquement les états d'un modèle ;
• détecter des comportements interdits.
15,,
Dr. F. MEKAHLIA
```

## Diapositive 16

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Principe des méthodes formelles: Utiliser les outils
mathématiques pour concevoir et si possible
réaliser des systèmes informatiques.
● Description formelle :
utilisation d’un modèle mathématique pour décrire le
comportement d’un système.
● Spécification formelle :
Exprimer des propriétés à l’aide d’un langage formel
● Vérification formelle :
Prouver formellement la satisfaction ou non d’une
propriété
16,,
Dr. F. MEKAHLIA
```

## Diapositive 17

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• L'idée générale est de remplacer une description trop
ambiguë par une représentation suffisamment
précise pour permettre un raisonnement rigoureux.
• L'objectif des méthodes formelles est d'assurer la qualité des
logiciels en proposant une méthode alternative aux méthodes
de test traditionnelle. Cette méthode repose principalement
sur un traitement symbolique des programmes et de propriétés
logiques qui expriment ce que l'on attend de ces programmes:
les spécifications.
17,,
Dr. F. MEKAHLIA
```

## Diapositive 18

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Reprenons l'exemple du billet :
• Une phrase informelle indique : « Un billet déjà
réservé ne peut pas être réservé une deuxième
fois. »
• Cette phrase exprime une règle importante. Nous
pouvons maintenant chercher à la représenter de
manière plus précise !!
18,,
Dr. F. MEKAHLIA
```

## Diapositive 19

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Définissons deux états : Disponible, Réservé.
• Puis deux actions : Réserver, Annuler.
• Le comportement attendu devient :
19,,
Disponible Réservé
Réservé
Annuler
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Schéma : deux états « Disponible » et « Réservé ». Une flèche va de Disponible vers Réservé, avec l'étiquette « Réservé » telle qu'imprimée dans la figure. Une transition « Annuler » revient de Réservé vers Disponible.

![Support original — chapitre 1, diapositive 19](../Chapitre-01/figures/chapitre-01-page-19.png)

**Note de lecture / correction :** Le texte de la diapositive nomme l'action « Réserver » ; la figure imprime « Réservé ». Il s'agit du nom de l'action de réservation, à distinguer du nom de l'état.

## Diapositive 20

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Nous pouvons alors examiner si une transition
permettrait de réserver directement un billet
déjà réservé. Si une telle transition existe dans le
modèle, elle doit être justifiée ou corrigée.
• Modéliser n'est pas encore tout vérifier: Le
dessin précédent représente le comportement
attendu. Il ne prouve pas automatiquement que
le programme respecte ce comportement.
20,,
Dr. F. MEKAHLIA
```

## Diapositive 21

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Pour vérifier la correction du système réel, il faut
notamment préciser :
• ce que signifie exactement chaque état ;
• quelles actions sont autorisées ;
• quelles propriétés doivent être respectées ;
• comment le modèle est relié à l'implémentation ;
• quelles hypothèses sont faites sur
l'environnement.
• Il est donc essentiel de distinguer le modèle du
programme réel.
21,,
Dr. F. MEKAHLIA
```

## Diapositive 22

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Du besoin à l'implémentation : cinq notions
essentielles !!
• 1-Le besoin: Le besoin décrit l'objectif de
l'utilisateur.
• Exemple :
-« Je veux réserver un billet de train. »
-Il répond principalement à la question : pourquoi
le système est-il nécessaire ?
22,,
Dr. F. MEKAHLIA
```

## Diapositive 23

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• 2-L'exigence: L'exigence précise un
comportement ou une contrainte attendue.
• Exemple :
-« Un billet déjà réservé ne doit pas pouvoir être
attribué à un autre utilisateur. »
-Elle doit être suffisamment claire pour pouvoir
être évaluée.
23,,
Dr. F. MEKAHLIA
```

## Diapositive 24

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• 3-La spécification: La spécification décrit de
manière structurée ce que le système doit faire et
les contraintes qu'il doit respecter.
• Elle peut être rédigée en langage naturel, avec
des tableaux, des diagrammes ou à l'aide d'un
langage formel.
• Une spécification formelle cherche à réduire
l'ambiguïté grâce à une notation mathématique
définie.
24,,
Dr. F. MEKAHLIA
```

## Diapositive 25

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Le modèle: Le modèle est une représentation
abstraite du système.
• Il peut décrire :
• les états possibles ;
• les actions ;
• les transitions ;
• les données ;
• les communications ;
• les propriétés pertinentes.
• Le modèle est construit pour répondre à une
question précise. Il ne doit pas nécessairement
reproduire tous les détails de l'implémentation.
25,,
Dr. F. MEKAHLIA
```

## Diapositive 26

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• L'implémentation: L'implémentation est le
programme effectivement développé.
• Par exemple, le modèle du billet peut être traduit
en classes Java, en transactions de base de
données et en interfaces.
26,,
Dr. F. MEKAHLIA
```

## Diapositive 27

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Besoin →
• Exigences ->
• Spécification ->
• Modèle Formel ->
• Vérification de propriétés ->
• Conception et implémentation ->
• Test et autres vérifications ->
• Validation,
27,,
Dr. F. MEKAHLIA
```

## Diapositive 28

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Systèmes Critiques :
•
Un système critique est un système dont la
panne peut avoir des conséquences
dramatiques, des morts ou des blessés graves,
des dégâts matériels importants,
ou des conséquences graves pour
l'environnement.
28,,
Dr. F. MEKAHLIA
```

## Diapositive 29

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Domaines critiques :
● les systèmes de transport : pilotage des avions, des
trains, logiciels embarqués automobiles,
● la production d'énergie : contrôle des centrales
nucléaires,
;
● la santé : chaînes de production de médicaments,
appareil médicaux (à rayonnement ou contrôle de dosages) ;
● le système financier : paiement électronique ;
● les applications militaires. Etc,
29,,
Dr. F. MEKAHLIA
```

## Diapositive 30

**Texte du support :**

```text
30,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Est-ce que le système (par un modèle) satisfait la spécification (par une formule) ?
Système (ex. : système HPC, application, etc.) — Modélisation → Modèle (ex. : modèle de transition d'états, modèle formel, etc.).
Spécification : φ, exprimée par une formule logique, par exemple LTL ou CTL.
Le modèle et la spécification sont les deux entrées de l'algorithme de model-checking, qui analyse le modèle par rapport à la formule.
Oui : le système satisfait la spécification, M ⊨ φ.
Non : le système ne satisfait pas la spécification, M ⊭ φ.
Le symbole ⊨ représente la satisfaction.

![Support original — chapitre 1, diapositive 30](../Chapitre-01/figures/chapitre-01-page-30.png)

## Diapositive 31

**Texte du support :**

```text
• Qu'est-ce qu'une spécification formelle ?
• Une spécification formelle décrit
mathématiquement certaines exigences ou
certains comportements attendus d'un système.
• Son intérêt est de rendre les règles suffisamment
précises pour permettre une analyse rigoureuse.
• Exemple:
• Nous souhaitons définir le comportement d'une
fonction qui retire un montant d'un compte.
• 31,,
DÉCOUVRIR LES MÉTHODES FORMELLES
Dr. F. MEKAHLIA
```

## Diapositive 32

**Texte du support :**

```text
• Supposons que :
• le solde initial est (s) ;
• le montant du retrait est (m) ;
• un retrait valide nécessite (m>0) et ( m>= s).
• Pour décrire ce que la fonction doit faire, on
utilise des préconditions et des postconditions
32,,
DÉCOUVRIR LES MÉTHODES FORMELLES
Dr. F. MEKAHLIA
```

![Support original — chapitre 1, diapositive 32](../Chapitre-01/figures/chapitre-01-page-32.png)

**Note de lecture / correction :** Coquille confirmée visuellement dans le support : « m >= s » est imprimé ici. Pour un retrait sans découvert, il faut m <= s, comme l'indique correctement la précondition de la page 33.

## Diapositive 33

**Texte du support :**

```text
• Précondition : [ s>=0 et-logique m>0 et- logique m<=s ]
• La précondition représente les conditions qui
doivent être satisfaites avant l'opération. càd Les
trois conditions doivent donc être vraies pour que
le retrait soit valide.
33,,
DÉCOUVRIR LES MÉTHODES FORMELLES
Dr. F. MEKAHLIA
```

![Support original — chapitre 1, diapositive 33](../Chapitre-01/figures/chapitre-01-page-33.png)

## Diapositive 34

**Texte du support :**

```text
• Postcondition : [ s’ =s-m ]
• La postcondition exprime le résultat attendu
après l'opération.
• Ici, (s') désigne le nouveau solde.
• Nous avons ainsi décrit une partie du contrat de
la fonction sans imposer un algorithme
particulier.
• Plusieurs implémentations peuvent respecter ce
contrat.
34,,
DÉCOUVRIR LES MÉTHODES FORMELLES
Dr. F. MEKAHLIA
```

## Diapositive 35

**Texte du support :**

```text
• Pourquoi utilise-t-on une précondition et une
postcondition ?
• La précondition indique ce qui doit être vrai avant
l'exécution de la fonction.
• La postcondition indique ce qui doit être vrai après
son exécution, si les conditions prévues sont
respectées.
• On peut résumer le contrat ainsi :
• {si précondition est vrai donc Le retrait est
valide} Exécution de la fonction du retrait { post
condition corrcet: Le nouveau solde correspond
au solde initial moins le retrait. }
35,,
DÉCOUVRIR LES MÉTHODES FORMELLES
Dr. F. MEKAHLIA
```

## Diapositive 36

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• L'idée importante en méthodes formelles : nous
décrivons ce que la fonction doit respecter, sans
imposer la manière de programmer cette
fonction.
• Par exemple, deux programmeurs peuvent
utiliser des algorithmes différents, mais leurs
implémentations doivent toutes les deux
respecter le contrat.
• Petite précision : ce contrat décrit le
comportement d'un retrait valide. Pour couvrir
aussi les retraits invalides, il faudrait spécifier ce
que la fonction doit faire lorsqu'une précondition
n'est pas satisfaite, par exemple refuser le
retrait.
36,,
Dr. F. MEKAHLIA
```

## Diapositive 37

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Pourquoi est-ce utile ?
• Une description informelle comme « retirer un
montant du compte » ne précise pas
nécessairement :
• si un retrait nul est accepté ;
• si un montant négatif est interdit ;
• si le solde peut devenir négatif ;
• quel doit être le nouveau solde.
• La spécification rend ces conditions explicites.
• Elle permet ensuite de concevoir des tests et,
avec une technique adaptée, de raisonner
formellement sur le programme. 37,,
Dr. F. MEKAHLIA
```

## Diapositive 38

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Le rôle de l'abstraction:
• Un modèle formel ne représente pas forcément
tous les détails du système réel.
• Il retient les informations nécessaires à l'analyse.
• Prenons un feu de circulation.
• Pour vérifier que deux directions ne sont jamais
simultanément au vert, nous pouvons
représenter uniquement les états des feux :
38,,
Dr. F. MEKAHLIA
```

## Diapositive 39

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• A_VERT
• A_orange
• A_ROUGE
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
• B_VERT
• B_orange
• B_ROUGE
• Nous n'avons pas besoin de représenter la forme du boîtier,
la couleur exacte des LED ou la température des
composants pour étudier cette propriété logique.
• Nous conservons les informations pertinentes et ignorons
les détails qui n'influencent pas la propriété étudiée.
• Cette démarche s'appelle l'abstraction.
39,,
Dr. F. MEKAHLIA
```

## Diapositive 40

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Pourquoi l'abstraction est-elle importante ?
• Sans abstraction, un système réel peut être trop
complexe à analyser.
• Avec une abstraction appropriée, on obtient un modèle
plus simple, que l'on peut étudier.
• Mais il existe un risque : si le modèle omet un élément
essentiel, une propriété vérifiée sur le modèle peut ne
pas être valable sur le système réel.
• Il faut donc justifier les choix de modélisation et les
hypothèses utilisées.
40,,
Dr. F. MEKAHLIA
```

## Diapositive 41

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
Quelles propriétés voulons-nous vérifier ?
• Jusqu'à présent, nous avons parlé de spécification et
de modèle. Il reste à définir précisément ce que l'on
veut vérifier.
• Il ne suffit pas de construire un modèle : il faut
formuler une question de correction.
• Les propriétés les plus usuelles (il est montré que
toute autre propriété peut être ramenée à une de ces
propriétés ou à une combinaison de plusieurs d’entre
elles)
41,,
Dr. F. MEKAHLIA
```

## Diapositive 42

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
● Accessibilité : un état donné est accessible depuis
l’état initial.
● Invariance : tous les états du système vérifient une
certaine propriété.
● Les propriétés de sécurité (Sûreté ) -
Safety: exprime qu'un événement ou un état
indésirable ne doit jamais se produire.
• On peut la résumer par :« Quelque chose de mauvais
ne doit jamais arriver. »
• Exemple : feu de circulation
• Deux directions A et B ne doivent jamais être
simultanément au vert.
42,,
Dr. F. MEKAHLIA
```

## Diapositive 43

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Accessibilité (Reachability) : un état donné est
accessible depuis l’état initial.
• Invariance (Invariance) : tous les états du système
vérifient une certaine propriété.
• Sécurité (Sûreté ) «Safety»: Quelque chose de mauvais
ne doit jamais arriver.
• Vivacité «Liveness»: Quelque chose de bon finira par
arriver.
• Équité (Fairness): Quelque chose se produira infiniment
souvent
43,,
Dr. F. MEKAHLIA
```

## Diapositive 44

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Accessibilité (Reachability) : une propriété
d'accessibilité indique qu'un état particulier du système
peut être atteint à partir de l'état initial en suivant une
suite de transitions.
• Question à se poser : Est-il possible d'atteindre cet état ?
• Exemple : feu de circulation
• Un feu de circulation possède trois états : Rouge, Vert et
Orange.
• Si le système démarre à l'état Rouge, l'état Vert est
accessible, car une transition permet de l'atteindre. En
revanche, si un état « Panne » n'est relié à aucune
transition accessible depuis l'état initial, cet état n'est pas
accessible.
À retenir : l'accessibilité concerne la possibilité d'atteindre
un état. 44,,
Dr. F. MEKAHLIA
```

## Diapositive 45

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Invariance (Invariance) : une propriété d'invariance est une
propriété qui doit rester vraie dans tous les états atteignables du
système, depuis l'état initial.
• Question à se poser : Cette propriété reste-t-elle toujours vraie
?
• Exemple : compte bancaire
• Supposons qu'un compte bancaire ne doit jamais avoir un solde
négatif. La propriété d'invariance est : s>=0
• Cette propriété doit être vraie à chaque étape de l'exécution.
• Solde initial : 1000 DA → propriété respectée.
• Après un retrait de 300 DA : 700 DA → propriété respectée.
• Après un retrait incorrect de 1200 DA : −200 DA → propriété
violée.
• Dans ce dernier cas, le système ne respecte pas l'invariance.
• À retenir : l'invariance est une propriété qui doit toujours rester
vraie. Elle constitue souvent une propriété de sûreté (Safety). 45,,
Dr. F. MEKAHLIA
```

## Diapositive 46

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Sécurité (Safety ): exprime qu'un événement ou
un état indésirable ne doit jamais se produire.
Exemple : feu de circulation ::: Deux directions A et B
ne doivent jamais être simultanément au vert.
Autres exemples
• un compte bancaire ne doit pas accepter des retraits
qui violent les règles de solde ;
• deux processus ne doivent pas entrer simultanément
dans une section critique exclusive ;
• un billet ne doit pas être attribué à deux utilisateurs ;
• un système ne doit pas autoriser une opération
interdite. 46,,
Dr. F. MEKAHLIA
```

## Diapositive 47

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Vivacité «Liveness»: Une propriété de vivacité exprime
qu'un événement souhaité finit par se produire.
• Exemple : traitement d'une demande
• Supposons qu'un utilisateur demande un service. Il ne
suffit pas que le système évite les erreurs. Il faut aussi que
la demande ne soit pas ignorée indéfiniment. Nous
souhaitons donc garantir que toute demande persistante
sera finalement traitée.
Autres exemples :
• une réservation valide finit par recevoir une réponse ;
• un processus qui attend son tour finit par accéder à la
ressource, sous les hypothèses de progression nécessaires ;
• un feu finit par autoriser le passage d'une direction qui
attend.
47,,
Dr. F. MEKAHLIA
```

## Diapositive 48

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Attention : une propriété de vivacité nécessite souvent
des hypothèses sur l'environnement ou
l'ordonnancement. Si un processus peut être
systématiquement privé de temps d'exécution, la
progression n'est pas automatiquement garantie.
48,,
Dr. F. MEKAHLIA
```

## Diapositive 49

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Équité (Fairness): l'équité est une condition qui
empêche certaines exécutions du système de négliger
indéfiniment une action ou un processus qui devrait
pouvoir progresser.
• Elle est particulièrement importante dans les
systèmes concurrents et les systèmes répartis.
• Question à se poser : Un processus risque-t-il
d'attendre indéfiniment alors qu'il devrait pouvoir
s'exécuter ?
• Exemple : accès à une imprimante partagée
49,,
Dr. F. MEKAHLIA
```

## Diapositive 50

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Deux processus, P_1 et P_2, souhaitent utiliser la
même imprimante.
• Si le système donne toujours la priorité à P_1, alors
P_2 peut attendre indéfiniment, même s'il demande
régulièrement l'accès à l'imprimante.
• Un mécanisme équitable peut garantir que P_2
obtiendra finalement son tour, sous les hypothèses
nécessaires sur le fonctionnement du système.
• À retenir : l'équité vise à éviter qu'un processus soit
continuellement défavorisé. Elle contribue à garantir
la progression des processus, mais ne garantit pas à
elle seule que toutes les opérations terminent.
50,,
Dr. F. MEKAHLIA
```

## Diapositive 51

**Texte du support :**

```text
DÉCOUVRIR LES MÉTHODES FORMELLES
• Synthèse des propriétés
51,,
Propriété Question principale Exemple
Safety (Sûreté) Quelque chose de mauvais peut-il arriver ? Deux utilisateurs ne réservent pas la
même place.
Liveness (Vivacité) Quelque chose de bon finit-il par arriver ? Une demande finit par être traitée.
Accessibilité Un état donné peut-il être atteint ? Le feu peut-il passer au vert ?
Invariance Une propriété reste-t-elle toujours vraie ? Le solde du compte reste positif ou
nul.
Équité (Fairness) Un processus risque-t-il d'être
indéfiniment négligé ?
Chaque processus obtient
éventuellement l'accès à
l'imprimante.
Dr. F. MEKAHLIA
```

## Diapositive 52

**Texte du support :**

```text
Merci ☺
52,,
```

# Chapitre 2 — Les principales familles de méthodes formelles

Support : Chapitre 02 Les principales familles de méthodes formelles MFGL Mekahlia.pdf
Source : https://drive.google.com/file/d/1CZ2R4IcFA3w60MJCRLiodZXp-LTr7snz/view?usp=classroom_web&authuser=0
Nombre de diapositives : 32

Le bloc « Texte du support » conserve la formulation de la diapositive. Les puces de police ont été remplacées par • et les notifications du lecteur ont été retirées. Les blocs complémentaires rendent les images/formules en texte ; les notes pédagogiques sont signalées séparément.

## Diapositive 1

**Texte du support :**

```text
UNIVERSITY OF SCIENCE AND TECHNOLOGY HOUARI BOUMEDIENE
FACULTY OF COMPUTER SCIENCE
Course
Méthodes formelles pour GL
ING 5 en Soft.Eng
Dr MEKAHLIA Fatma Zohra
Associate Professor
Laboratoire de Modélisation, Vérification et Evaluation des Performances des systèmes
complexes (MOVEP)
Bureau 123
1
,,
Chapter 2:
Les principales familles de
méthodes formelles
```

## Diapositive 2

**Texte du support :**

```text
INTRODUCTION
• Il existe plusieurs méthodes formelles parce que
les problèmes à étudier sont différents.
• Un programme séquentiel, un protocole réseau,
un système embarqué, un système de contrôle,
un système IOT et une application probabiliste
ne se décrivent pas nécessairement de la même
manière.
• L'objectif n'est donc pas d'appliquer toutes les
méthodes à tous les problèmes, mais de choisir
celle qui correspond à la nature du système et à
la propriété recherchée.
2
,,
Dr. F. MEKAHLIA
```

## Diapositive 3

**Texte du support :**

```text
AUTOMATES ET SYSTÈMES DE TRANSITIONS
• Un système de transitions représente :
• les états possibles du système ;
• les transitions entre ces états ;
• les actions qui provoquent les changements.
Exemple : réservation
DISPONIBLE ── réserver ──→ RÉSERVÉ
RÉSERVÉ ───── annuler ───→ DISPONIBLE
• Ce modèle permet de comprendre les changements
d'état autorisés.
3
,,
Dr. F. MEKAHLIA
```

## Diapositive 4

**Texte du support :**

```text
AUTOMATES ET SYSTÈMES DE TRANSITIONS
Quand l'utiliser ?
• système de contrôle ;
• protocole à états ;
• interface réactive ;
• système dont le comportement dépend d'un état
courant.
Limite : si le système contient beaucoup de
variables et de composants, le nombre d'états peut
devenir très élevé.
4
,,
Dr. F. MEKAHLIA
```

## Diapositive 5

**Texte du support :**

```text
AUTOMATES COMMUNICANTS
• Les automates communicants représentent
plusieurs composants possédants chacun leurs
états et interagissant par des communications ou
des synchronisations.
Exemple :
• Client ←── requête / réponse ──→ Serveur
• On peut étudier si le client attend correctement
une réponse, si le serveur peut recevoir les
requêtes et si certaines interactions conduisent à
un blocage.
5
,,
Dr. F. MEKAHLIA
```

## Diapositive 6

**Texte du support :**

```text
AUTOMATES COMMUNICANTS
Quand les utiliser ?
• protocoles de communication ;
• systèmes distribués ;
• composants concurrents ;
• systèmes client-serveur.
6
,,
Dr. F. MEKAHLIA
```

## Diapositive 7

**Texte du support :**

```text
RÉSEAUX DE PETRI
• Les réseaux de Petri permettent de représenter la
concurrence, la synchronisation et le partage de
ressources.
• Ils utilisent notamment des places, des transitions
et des jetons.
• Dans un modèle de réservation, un jeton peut
représenter la disponibilité d'un billet. Une
réservation consomme cette disponibilité et
empêche une seconde réservation tant que le billet
n'a pas été libéré.
7
,,
Dr. F. MEKAHLIA
```

## Diapositive 8

**Texte du support :**

```text
RÉSEAUX DE PETRI
Quand les utiliser ?
• gestion de ressources ;
• synchronisation ;
• systèmes concurrents ;
• workflows ;
• processus industriels.
8
,,
Dr. F. MEKAHLIA
```

## Diapositive 9

**Texte du support :**

```text
ALGÈBRES DE PROCESSUS
• Les algèbres de processus offrent des notations
mathématiques pour décrire et composer les
comportements de processus concurrents.
• Elles permettent notamment de raisonner sur la
manière dont les processus interagissent et sur les
différences ou similitudes entre leurs
comportements.
9
,,
Dr. F. MEKAHLIA
```

## Diapositive 10

**Texte du support :**

```text
ALGÈBRES DE PROCESSUS
Quand les utiliser ?
•description de systèmes concurrents ;
•composition de composants ;
•communication et synchronisation ;
•comparaison de comportements.
10,,
Dr. F. MEKAHLIA
```

## Diapositive 11

**Texte du support :**

```text
LOGIQUE DE HOARE
•La logique de Hoare permet de raisonner sur
les programmes à partir de préconditions et de
postconditions.
• Sa notation fondamentale est :
• [ {P}\ programme\ {Q} ]
• où :
•(P) est la précondition ;
•(C) est une commande ou un programme ;
•(Q) est la postcondition.
11,,
Dr. F. MEKAHLIA
```

## Diapositive 12

**Texte du support :**

```text
LOGIQUE DE HOARE
Exemple :
• [ {x=5} x:=x+1 {x=6} ]
Lecture :
• Si (x=5) avant l'exécution de l'instruction, alors
(x=6) après cette instruction.
• Cette logique sera particulièrement utile pour
vérifier des programmes séquentiels.
• Elle ne suffit toutefois pas, à elle seule, à traiter
toutes les propriétés de concurrence et de
comportement temporel.
12,,
Dr. F. MEKAHLIA
```

## Diapositive 13

**Texte du support :**

```text
LOGIQUES TEMPORELLES : LTL ET CTL
• Les logiques temporelles permettent d'exprimer
des propriétés qui portent sur l'évolution du
système.
Par exemple :
• une situation dangereuse ne se produit jamais ;
• une demande finit par être satisfaite ;
• une ressource n'est jamais attribuée simultanément à
deux processus.
• cette logique permet d’exprimer propriétés sur
séquences d’observations
13,,
Dr. F. MEKAHLIA
```

## Diapositive 14

**Texte du support :**

```text
LOGIQUES TEMPORELLES : LTL ET CTL
• Utilisation de connecteurs temporels et de
quantificateurs sur les chemins
• Pas de variable (instants implicites), mais
modalités.
• Temporel ≠ temporisé : logiques temporelles ne
quantifient pas écoulement du temps.
• les deux logiques (approches) importantes sont :
• LTL (Linear Temporal Logic) : propriétés des séquences
d’exécutions (futur déterminé)
• CTL (Computation Tree Logic): propriétés de l’arbre
d’exécutions (tous les futurs possibles)
14,,
Dr. F. MEKAHLIA
```

## Diapositive 15

**Texte du support :**

```text
MODEL CHECKING
• Le model checking est une technique de vérification
automatique d'un modèle par rapport à une propriété
formelle.
Le principe général est :
• Modèle du système
+
• Propriété à vérifier
↓
• Model checker
↓
• La propriété est-elle satisfaite ?
↓
• Résultat et, si possible, contre-exemple
15,,
Dr. F. MEKAHLIA
```

## Diapositive 16

**Texte du support :**

```text
MODEL CHECKING
• Un contre-exemple est une séquence de
transitions montrant comment la propriété est
violée.
• Le model checking permet de vérifier
systématiquement les comportements
représentés par le modèle, dans les limites de la
technique et de l'outil employés.
• Il ne signifie pas que l'on peut automatiquement
vérifier n'importe quel programme réel sans
abstraction ni hypothèses.
16,,
Dr. F. MEKAHLIA
```

## Diapositive 17

**Texte du support :**

```text
MODEL CHECKING
• Un contre-exemple est une séquence de
transitions montrant comment la propriété est
violée.
• Le model checking permet de vérifier
systématiquement les comportements
représentés par le modèle, dans les limites de la
technique et de l'outil employés.
• Il ne signifie pas que l'on peut automatiquement
vérifier n'importe quel programme réel sans
abstraction ni hypothèses.
17,,
Dr. F. MEKAHLIA
```

## Diapositive 18

**Texte du support :**

```text
TYPES ABSTRAITS DE DONNÉES ET LANGAGE Z
• Les types abstraits de données permettent de décrire
les opérations d'une structure de données et les
propriétés qu'elles doivent respecter,
indépendamment de leur implémentation.
• Le langage Z permet de spécifier formellement des
états, des opérations et des invariants à l'aide de la
théorie des ensembles et de la logique des prédicats.
• Exemple : pour un compte bancaire, on peut définir
un état représentant le solde et un invariant exigeant
que ce solde reste non négatif.
• Ces approches sont particulièrement utiles pour
préciser les données et les contraintes structurelles.
18,,
Dr. F. MEKAHLIA
```

## Diapositive 19

**Texte du support :**

```text
MODÈLES PROBABILISTES
• Certaines propriétés portent non seulement sur les
comportements possibles, mais aussi sur leurs
probabilités.
Par exemple :
• quelle est la probabilité qu'une requête soit traitée en moins
d'un certain délai ?
• quelle est la probabilité qu'un système subisse une défaillance ?
• quelle est la probabilité d'atteindre un état indésirable ?
• Les chaînes de Markov et le model checking
probabiliste permettent d'étudier certains de ces
problèmes.
• Ces méthodes sont utiles lorsque les probabilités, la
fiabilité ou l'évaluation des performances font partie
des objectifs. 19,,
Dr. F. MEKAHLIA
```

## Diapositive 20

**Texte du support :**

```text
COMMENT CHOISIR UNE MÉTHODE FORMELLE ?
Partir du problème, et non du formalisme
• ON ne doit pas choisir une méthode simplement parce
qu'il nous la connaît. Main plutôt, on doit d'abord
identifier ce qu'il faut représenter et vérifier.
• Une démarche simple comporte quatre étapes.
• Étape 1 : Identifier la nature du système
• Est-ce un programme séquentiel, un système à états,
un système concurrent, un protocole distribué ou un
système probabiliste ?
20,,
Dr. F. MEKAHLIA
```

## Diapositive 21

**Texte du support :**

```text
COMMENT CHOISIR UNE MÉTHODE FORMELLE ?
Étape 2 : Identifier la propriété
• Veut-on vérifier une précondition et une postcondition,
un invariant, une propriété temporelle, une absence de
blocage ou une probabilité ?
Étape 3 : Choisir un modèle adapté
• Par exemple, un automate peut convenir pour décrire
les états d'un feu de circulation, alors qu'un réseau de
Petri peut mieux représenter des processus
concurrents qui se partagent des ressources.
Étape 4 : Choisir une technique de vérification
• Une propriété peut être étudiée par raisonnement
logique, preuve, analyse d'un modèle ou model
checking.
21,,
Dr. F. MEKAHLIA
```

## Diapositive 22

**Texte du support :**

```text
COMMENT CHOISIR UNE MÉTHODE FORMELLE ?
22,,
Dr. F. MEKAHLIA
Si le problème porte principalement sur... On peut envisager...
Préconditions et postconditions d'un programme Logique de Hoare
États et transitions Automates / systèmes de transitions
Communication entre composants Automates communicants
Concurrence et synchronisation Réseaux de Petri
Composition de processus Algèbres de processus
Propriétés sur l'évolution dans le temps LTL / CTL
Vérification automatique d'un modèle Model checking
Données et invariants Types abstraits / Z
Probabilités et fiabilité Chaînes de Markov et méthodes probabilistes
```

## Diapositive 23

**Texte du support :**

```text
COMMENT INTÉGRER LES MÉTHODES FORMELLES
DANS LE CYCLE DE VIE ?
Le cycle classique reste présent
• Il serait incorrect de présenter les méthodes formelles
comme un nouveau cycle qui supprimerait les tests.
• Le cycle de développement conserve ses activités
habituelles : besoins, exigences, conception,
implémentation, tests, validation, déploiement et
maintenance.
• Ce qui change, c'est que certaines activités de
spécification et de vérification peuvent être réalisées
de manière plus rigoureuse, à différents moments du
développement. 23,,
Dr. F. MEKAHLIA
```

## Diapositive 24

**Texte du support :**

```text
COMMENT INTÉGRER LES MÉTHODES FORMELLES
DANS LE CYCLE DE VIE ?
• Besoins
↓
• Exigences
↓
• Spécification
↓
• Modélisation formelle
↓
• Vérification du modèle
↓
• Conception et implémentation
↓
• Vérification de l'implémentation + Tests
↓
• Validation
↓
• Déploiement
↓
• Maintenance 24,,
Dr. F. MEKAHLIA
```

## Diapositive 25

**Texte du support :**

```text
QUE VÉRIFIE-T-ON À CHAQUE NIVEAU ?
• Au niveau des exigences : cherche-t-on à
éliminer les ambiguïtés et les contradictions ?
• Au niveau de la spécification : les règles sont- elles cohérentes et suffisamment précises ?
• Au niveau du modèle : le comportement
représenté respecte-t-il les propriétés attendues ?
25,,
```

## Diapositive 26

**Texte du support :**

```text
QUE VÉRIFIE-T-ON À CHAQUE NIVEAU ?
• Au niveau du programme : l'implémentation
respecte-t-elle la spécification ou les propriétés
établies ?
• Au niveau des tests : le système réel se
comporte-t-il comme prévu sur les scénarios
sélectionnés ?
• Ces activités se complètent, mais elles ne
donnent pas automatiquement les mêmes
garanties.
26,,
```

## Diapositive 27

**Texte du support :**

```text
QUE VÉRIFIE-T-ON À CHAQUE NIVEAU ?
Exemple complet : feu de circulation
• Le besoin est de contrôler deux directions
routières.
• Une exigence est : « Les deux directions ne
doivent jamais être simultanément au vert. »
• On construit ensuite un modèle avec des états et
des transitions.
• On exprime la propriété de sécurité.
• On vérifie le modèle.
27,,
```

## Diapositive 28

**Texte du support :**

```text
QUE VÉRIFIE-T-ON À CHAQUE NIVEAU ?
• On implémente le contrôleur.
• On réalise des tests sur le logiciel et, selon le
contexte, sur le système matériel.
• Enfin, on valide que le système répond au besoin
opérationnel.
• La méthode formelle apporte une analyse
rigoureuse du modèle. Les tests permettent
également d'observer l'implémentation et son
comportement dans son environnement.
28,,
```

## Diapositive 29

**Texte du support :**

```text
AVANTAGES ET LIMITES DES MÉTHODES FORMELLES
• Réduire les ambiguïtés
Une spécification formelle oblige à préciser les règles.
• Détecter les erreurs plus tôt
Une contradiction dans une spécification ou une
transition incorrecte peut être identifiée avant que le
logiciel soit complètement développé.
• Raisonner sur les propriétés
On peut exprimer des invariants, des propriétés de
sécurité, des propriétés de vivacité et d'autres
contraintes.
29,,
```

## Diapositive 30

**Texte du support :**

```text
AVANTAGES ET LIMITES DES MÉTHODES
FORMELLES
• Étudier les systèmes concurrents
Les automates communicants, les réseaux de Petri
et d'autres modèles permettent d'étudier les
interactions entre processus.
• Renforcer la confiance
Les méthodes formelles peuvent fournir des
garanties précises sur le modèle ou le programme
étudié.
30,,
```

## Diapositive 31

**Texte du support :**

```text
AVANTAGES ET LIMITES DES MÉTHODES
FORMELLES
Les méthodes formelles présentent aussi des
difficultés.
• Elles demandent un effort de modélisation.
• Certains formalismes nécessitent des connaissances
mathématiques.
• Un modèle incorrect peut conduire à une conclusion
inadaptée au système réel.
• Le nombre d'états peut devenir trop grand.
• Certaines preuves demandent du temps et des
compétences spécialisées.
31,,
```

## Diapositive 32

**Texte du support :**

```text
Merci ☺
32,,
```

# Chapitre 3 — Logique de Hoare : spécification et vérification de programmes

Support : Chapitre 03 Logique de Hoare.pdf
Source : https://drive.google.com/file/d/1xhBbrrmuE7iUviFPHgyiGwUahMoIBhAi/view?usp=classroom_web&authuser=0
Nombre de diapositives : 29

Le bloc « Texte du support » conserve la formulation de la diapositive. Les puces de police ont été remplacées par • et les notifications du lecteur ont été retirées. Les blocs complémentaires rendent les images/formules en texte ; les notes pédagogiques sont signalées séparément.

## Diapositive 1

**Texte du support :**

```text
UNIVERSITY OF SCIENCE AND TECHNOLOGY HOUARI BOUMEDIENE
FACULTY OF COMPUTER SCIENCE
Course
Méthodes formelles pour GL
ING 5 en Soft.Eng
Dr MEKAHLIA Fatma Zohra
Associate Professor
Laboratoire de Modélisation, Vérification et Evaluation des Performances des systèmes
complexes (MOVEP)
Bureau 123
1
,,
Chapter 3:
Logique de Hoare: spécification et vérification de programme
```

## Diapositive 2

**Texte du support :**

```text
INTRODUCTION
• En génie logiciel, le développement d’un
programme ne consiste pas uniquement à écrire
du code qui semble fonctionner. Il faut également
s’assurer que le programme respecte les
exigences qui lui sont imposées.
2
,,
Dr. F. MEKAHLIA
```

## Diapositive 3

**Texte du support :**

```text
SYSTÈME DE RÉSERVATION DE PLACES POUR
UN ÉVÉNEMENT.
3
,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Le problème : système de réservation de places.
Événement : 10 places au total. Un utilisateur fait une demande de réservation.
Ce que doit faire le système :
1. Vérifier qu'une place est disponible.
2. Attribuer une place à l'utilisateur si possible.
3. Diminuer le nombre de places disponibles.
4. Confirmer la réservation.
5. Rejeter la demande si aucune place n'est disponible.
Organigramme : demande de réservation → une place disponible ?
Oui → attribuer la place + diminuer le compteur + confirmer.
Non → rejeter la demande.

![Support original — chapitre 3, diapositive 3](../Chapitre-03/figures/chapitre-03-page-03.png)

## Diapositive 4

**Texte du support :**

```text
SYSTÈME DE RÉSERVATION DE PLACES POUR
UN ÉVÉNEMENT
4
,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

La diapositive reprend le système de réservation et ajoute quatre erreurs possibles :
1. Le nombre de places devient négatif : places disponibles = -1.
2. Le système confirme une réservation alors qu'il n'y a plus de place.
3. Le compteur n'est pas correctement mis à jour : il affiche 10 places disponibles alors qu'une place a été prise.
4. Une réservation est confirmée sans que la place ait réellement été attribuée.

![Support original — chapitre 3, diapositive 4](../Chapitre-03/figures/chapitre-03-page-04.png)

## Diapositive 5

**Texte du support :**

```text
SYSTÈME DE RÉSERVATION DE PLACES POUR
UN ÉVÉNEMENT
• La question fondamentale est donc la suivante :
• Comment démontrer que le programme
respecte les règles de réservation, et pas
seulement vérifier qu’il fonctionne pour
quelques exemples ?
5
,,
Dr. F. MEKAHLIA
```

## Diapositive 6

**Texte du support :**

```text
6
,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Comment Hoare aide à spécifier et à garantir la correction ?
La logique de Hoare permet de décrire, pour chaque étape, ce qui doit être vrai avant et après l'exécution d'une action.
Exemple de spécification avec Hoare :
1. Vérification de la disponibilité : {places >= 0} if places > 0 then ... {places >= 0}.
2. Attribution de la place : {places > 0 ∧ user ∉ reservations} attribuer_place(user) {user ∈ reservations}.
3. Mise à jour du compteur : {places > 0} places := places - 1 {places >= 0}.
4. Confirmation : {user ∈ reservations ∧ places >= 0} confirmer() {reservation_confirmée(user)}.
5. Rejet si aucune place : {places = 0} rejeter() {aucune réservation confirmée}.
Que garantit Hoare ? Le nombre de places ne devient jamais négatif ; une réservation n'est confirmée que si une place a réellement été attribuée ; le compteur est correctement mis à jour ; les branches succès/échec sont séparées et vérifiées.
En résumé : passer d'un programme qui « semble correct » à une spécification formelle prouvant le respect des règles, même dans les situations particulières.

![Support original — chapitre 3, diapositive 6](../Chapitre-03/figures/chapitre-03-page-06.png)

**Note de lecture / correction :** Il s'agit des contrats schématiques affichés dans l'infographie. Leur preuve exige aussi de préciser les effets des opérations comme attribuer_place et confirmer.

## Diapositive 7

**Texte du support :**

```text
DÉFINITION DE LA LOGIQUE DE HOARE
• La logique de Hoare est une méthode de
raisonnement formel permettant de spécifier et de
vérifier la correction d’un programme. Elle permet de
raisonner sur les effets des instructions à partir de
propriétés exprimées sous forme logique.
• Elle repose sur trois éléments :
• une précondition : ce qui doit être vrai avant
l’exécution ;
• une instruction ou un programme : ce qui est exécuté ;
• une postcondition : ce qui doit être vrai après
l’exécution.
• Ces trois éléments forment un triplet de Hoare. 7
,,
Dr. F. MEKAHLIA
```

## Diapositive 8

**Texte du support :**

```text
DÉFINITION DE LA LOGIQUE DE HOARE
8
,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Le triplet de Hoare : une façon de spécifier et de garantir la correction d'un programme.
Un triplet {P} C {Q} exprime que, si la précondition P est vraie avant l'exécution du code C, alors la postcondition Q sera vraie après son exécution.
Exemple : réservation de places. Le système dispose de 10 places ; un utilisateur effectue une réservation.
Précondition P : 0 <= nbPlaces <= 10 ; utilisateur valide ; aucune réservation en cours pour cet utilisateur.
Code C :
if nbPlaces > 0 then
    attribuerPlace();
    nbPlaces := nbPlaces - 1;
    confirmer();
else
    rejeter();
end if
Postcondition Q : 0 <= nbPlaces <= 10. Si la réservation est confirmée : nbPlaces = nbPlaces_0 - 1 et une place est attribuée à l'utilisateur. Sinon : nbPlaces = nbPlaces_0 et aucune place n'est attribuée.
Pourquoi cela aide ? Raisonner sur la correction sans exécuter le programme ; vérifier que les propriétés importantes sont conservées ; détecter les erreurs possibles ; prouver le respect des règles de réservation.
Erreurs possibles sans spécification correcte : nombre de places négatif ; confirmation sans place disponible ; compteur mal mis à jour ; réservation confirmée sans attribution.
Le triplet relie une précondition (ce que l'on suppose avant), un programme (le code à vérifier) et une postcondition (ce que l'on garantit après).

![Support original — chapitre 3, diapositive 8](../Chapitre-03/figures/chapitre-03-page-08.png)

**Note de lecture / correction :** La lecture « après l'exécution » doit être précisée : en correction partielle, Q est garanti si l'exécution termine normalement. La terminaison demande une preuve supplémentaire.

## Diapositive 9

**Texte du support :**

```text
LE PROGRAMME ET SON ÉTAT
• Pour raisonner formellement sur un programme,
il faut préciser les variables qui décrivent son
état.
• Un état peut être représenté par une affectation
de valeurs à ces variables,
• L'état décrit donc les valeurs des variables à un
instant donné de l'exécution.
• Une instruction transforme généralement un état
en un autre état.
• Par exemple : x := x + 2
• À partir de l'état x=3, l'exécution produit
l'état x=5.
9
,,
Dr. F. MEKAHLIA
```

## Diapositive 10

**Texte du support :**

```text
LES ASSERTIONS
10,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Les assertions peuvent utiliser :
1. Les comparaisons =, ≠, <, ≤, >, ≥. Exemples : nbPlaces = 0 ; nbPlaces ≠ 10 ; nbPlaces < 5 ; nbPlaces ≤ 10 ; nbPlaces > 0 ; nbPlaces ≥ 0.
2. Les connecteurs logiques ∧, ∨, ¬, qui combinent ou inversent des propositions. Exemples : nbPlaces > 0 ∧ utilisateurValide ; nbPlaces = 0 ∨ nbPlaces < 0 ; ¬(nbPlaces = 0).
3. L'implication logique ⇒, qui exprime qu'une condition en entraîne une autre. Exemples affichés : nbPlaces > 0 ⇒ réservationPossible ; (nbPlaces = 0 ∧ réservationConfirmée) ⇒ rejetDemande.
4. Les quantificateurs : ∀, « pour tout » ; ∃, « il existe ».
Exemples universels : ∀u ∈ utilisateurs, u.valide = vrai ; ∀p ∈ places, 0 ≤ p ≤ 10.
Exemples existentiels : ∃u ∈ utilisateurs, u.reservationActive = vrai ; ∃p ∈ places, p.disponible = vrai.
En résumé : les assertions combinent comparaisons, connecteurs, implication et éventuellement quantificateurs pour exprimer précisément les conditions et propriétés à vérifier.

![Support original — chapitre 3, diapositive 10](../Chapitre-03/figures/chapitre-03-page-10.png)

**Note de lecture / correction :** Ces exemples sont reproduits comme illustrations syntaxiques du support ; ils ne constituent pas à eux seuls une spécification complète et cohérente du système.

## Diapositive 11

**Texte du support :**

```text
LOGIQUE PROPOSITIONNELLE ET PRÉDICATS
11,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Connecteurs logiques : combiner des propositions pour former de nouvelles assertions.
Négation : ¬P, négation de P. Exemple : x ≤ 0 si P est x > 0.
Conjonction : P ∧ Q, P et Q. Exemple : x > 0 ∧ y > 0.
Disjonction : P ∨ Q, P ou Q. Exemple : x = 0 ∨ x = 1.
Implication : P ⇒ Q, si P alors Q. Exemple : x > 1 ⇒ x > 0.
Équivalence : P ⇔ Q ; P et Q ont la même valeur logique.
À retenir : construire des assertions plus complexes à partir de propositions simples ; exprimer des conditions, relations et règles dans les spécifications ; utiliser ces connecteurs dans les préconditions, postconditions et invariants.

![Support original — chapitre 3, diapositive 11](../Chapitre-03/figures/chapitre-03-page-11.png)

## Diapositive 12

**Texte du support :**

```text
PRÉDICATS ET VARIABLES
• Un prédicat est une expression logique dont la
valeur de vérité dépend des valeurs des variables.
• Les préconditions et postconditions sont
généralement des prédicats sur l'état du
programme.
12,,
Dr. F. MEKAHLIA
```

## Diapositive 13

**Texte du support :**

```text
LES RÈGLES FONDAMENTALES DE LA LOGIQUE DE
HOARE
• Règle de l’affectation: La règle de l’affectation
permet de déterminer la condition qui doit être
vraie avant l’exécution pour obtenir le résultat
souhaité après l’exécution.
• Exemple :
• On considère l’instruction x:=x+2 et on souhaite
obtenir x=10 à la fin.
• Avant l’exécution : x=8.
• Instruction exécutée : x:=x+2
• Après l’exécution : x=10
• On obtient le triplet de Hoare :
13,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Triplet affiché : {x = 8} x := x + 2 {x = 10}.

![Support original — chapitre 3, diapositive 13](../Chapitre-03/figures/chapitre-03-page-13.png)

## Diapositive 14

**Texte du support :**

```text
LES RÈGLES FONDAMENTALES DE LA
LOGIQUE DE HOARE
• La règle de la séquence permet de vérifier un
programme composé de plusieurs instructions
exécutées l’une après l’autre. Le résultat de la
première instruction devient le point de départ de
la deuxième.
• Exemple :
• On considère le programme :
x := x + 1;
y := x * 2;
14,,
Dr. F. MEKAHLIA
```

## Diapositive 15

**Texte du support :**

```text
LES RÈGLES FONDAMENTALES DE LA LOGIQUE DE
HOARE
• On suppose initialement que x=2.
Première instruction (C1) : x:=x+1, donc x=3.
Deuxième instruction (C2): y:=x*2, donc y=6.
• On obtient le triplet de Hoare :
15,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Triplet affiché : {x = 2} C1 ; C2 {x = 3 ∧ y = 6}, avec C1 : x := x + 1 et C2 : y := x * 2.

![Support original — chapitre 3, diapositive 15](../Chapitre-03/figures/chapitre-03-page-15.png)

## Diapositive 16

**Texte du support :**

```text
LES RÈGLES FONDAMENTALES DE LA
LOGIQUE DE HOARE
• La règle de la condition permet de vérifier un
programme qui contient un choix entre deux
branches. Il faut vérifier que chaque branche
garantit le résultat souhaité.
• Exemple : On considère le programme :
• si x >= 0 alors
• y := x
• sinon
• y := -x
• On veut garantir que y >=0.
• Première branche : si x >= 0, alors y:=x, donc y>0.
• Deuxième branche : si x<0, alors y:=-x, donc y>0. 16,,
Dr. F. MEKAHLIA
```

**Note de lecture / correction :** Le support écrit « donc y > 0 » dans la première branche. Si x = 0, y = 0 ; la conclusion correcte est y >= 0. Le résultat global annoncé aux pages 16–17 est bien y >= 0.

## Diapositive 17

**Texte du support :**

```text
LES RÈGLES FONDAMENTALES DE LA
LOGIQUE DE HOARE
• Les deux branches garantissent que y >= 0. On
obtient donc :
17,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Triplet affiché : {true} C {y ≥ 0}, où C est la conditionnelle calculant y := x si x ≥ 0, sinon y := -x.

![Support original — chapitre 3, diapositive 17](../Chapitre-03/figures/chapitre-03-page-17.png)

## Diapositive 18

**Texte du support :**

```text
LES RÈGLES FONDAMENTALES DE LA
LOGIQUE DE HOARE
• La règle de conséquence permet d’adapter une
preuve existante en imposant une condition
initiale plus stricte ou en acceptant un résultat
final moins exigeant.
• Exemple : On considère l’instruction :
x:=x+1
• On sait que :
• Or, si x=6, alors x >= 0. On peut donc remplacer
la postcondition x=6 par une condition moins
stricte, x >= 0. 18,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Triplet connu affiché : {x = 5} x := x + 1 {x = 6}.

![Support original — chapitre 3, diapositive 18](../Chapitre-03/figures/chapitre-03-page-18.png)

## Diapositive 19

**Texte du support :**

```text
LES RÈGLES FONDAMENTALES DE LA
LOGIQUE DE HOARE
• On obtient :
19,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Triplet obtenu : {x = 5} x := x + 1 {x ≥ 0}.

![Support original — chapitre 3, diapositive 19](../Chapitre-03/figures/chapitre-03-page-19.png)

## Diapositive 20

**Texte du support :**

```text
PRÉCONDITION LA PLUS FAIBLE
• La précondition la plus faible permet de
déterminer la condition minimale qui doit être
vraie avant l’exécution d’un programme pour
garantir le résultat souhaité après son exécution.
• La précondition la plus faible d’un programme C,
pour une postcondition Q, est notée :
20,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Notation affichée : wp(C, Q).

![Support original — chapitre 3, diapositive 20](../Chapitre-03/figures/chapitre-03-page-20.png)

## Diapositive 21

**Texte du support :**

```text
PRÉCONDITION LA PLUS FAIBLE
• Elle représente la condition la moins restrictive
qui garantit que, si le programme termine, le
résultat obtenu satisfait la postcondition Q.
• On parle de précondition la plus faible parce
qu’elle impose le moins de contraintes possible.
Toute autre précondition suffisante pour garantir
Q doit impliquer cette précondition.
• Exemple: Considérons le programme :
x := x + 3
• On souhaite obtenir après l’exécution :
21,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Postcondition de l'exemple : Q : x > 7, pour le programme x := x + 3.

![Support original — chapitre 3, diapositive 21](../Chapitre-03/figures/chapitre-03-page-21.png)

**Note de lecture / correction :** Cette page décrit une garantie « si le programme termine », donc une lecture de correction partielle. Dans une convention fréquente, wlp désigne la plus faible précondition libérale (correction partielle) et wp inclut la terminaison. Les exemples d'affectations et de compositions sans boucle du support ne posent pas ce problème de terminaison.

## Diapositive 22

**Texte du support :**

```text
PRÉCONDITION LA PLUS FAIBLE
• Pour trouver la précondition la plus faible, on
remplace x par x+3 dans la postcondition :
• On obtient :
• Donc :
22,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

wp(x := x + 3, x > 7)
On obtient : x + 3 > 7.
Donc : wp(x := x + 3, x > 7) = x > 4.

![Support original — chapitre 3, diapositive 22](../Chapitre-03/figures/chapitre-03-page-22.png)

## Diapositive 23

**Texte du support :**

```text
PRÉCONDITION LA PLUS FAIBLE
• La précondition la plus faible se calcule selon la
structure du programme.
- Affectation : on remplace la variable modifiée par
son expression dans la postcondition.
*Séquence : on calcule d’abord la précondition de
la deuxième instruction, puis celle de la première.
23,,
```

**Transcription complémentaire des éléments visuels :**

Affectation : wp(x := E, Q) = Q[E/x].
Séquence : wp(C1 ; C2, Q) = wp(C1, wp(C2, Q)).

![Support original — chapitre 3, diapositive 23](../Chapitre-03/figures/chapitre-03-page-23.png)

## Diapositive 24

**Texte du support :**

```text
PRÉCONDITION LA PLUS FAIBLE
• Condition : on vérifie les deux branches en tenant
compte de la condition qui déclenche chacune
d’elles.
24,,
Dr. F. MEKAHLIA
```

**Transcription complémentaire des éléments visuels :**

Conditionnelle :
wp(if B then C1 else C2, Q)
  = (B ⇒ wp(C1, Q)) ∧ (¬B ⇒ wp(C2, Q)).

![Support original — chapitre 3, diapositive 24](../Chapitre-03/figures/chapitre-03-page-24.png)

## Diapositive 25

**Texte du support :**

```text
LES NOTIONS ESSENTIELLES SONT LES SUIVANTES :
Notion Rôle
Assertion Exprimer une propriété logique de l'état du programme.
Précondition Définir les conditions initiales nécessaires.
Postcondition Décrire le résultat attendu.
Triplet de Hoare Relier une précondition, un programme et une
postcondition.
Règle d'affectation Déterminer les conditions nécessaires avant une
affectation.
Règle de séquence Composer les preuves de plusieurs instructions.
Règle de condition Vérifier les différentes branches d'une structure
conditionnelle.
Règle de conséquence Renforcer une précondition ou affaiblir une
postcondition.
Précondition la plus faible Calculer la condition minimale suffisante pour obtenir
un résultat.
Invariant de boucle Démontrer une propriété préservée au cours des
itérations.
Variante de boucle Justifier la terminaison.
Correction partielle Garantir le résultat si le programme termine
normalement.
Correction totale Garantir le résultat et la terminaison.
25,,
Dr. F. MEKAHLIA
```

## Diapositive 26

**Texte du support :**

```text
Merci ☺
26,,
```

## Diapositive 27

**Texte du support :**

```text
Merci ☺
27,,
```

## Diapositive 28

**Texte du support :**

```text
Merci ☺
28,,
```

## Diapositive 29

**Texte du support :**

```text
Merci ☺
29,,
```

# Chapitre 4 — Automates et systèmes de transitions

Support : Chapitre 04 Automates et systèmes de transitions.pptx.pdf
Source : https://drive.google.com/file/d/1eDuuUoHNey9UokR1LVwAaAjRLksolvmT/view?usp=classroom_web&authuser=0
Nombre de diapositives : 42

Le bloc « Texte du support » conserve la formulation de la diapositive. Les puces de police ont été remplacées par • et les notifications du lecteur ont été retirées. Les blocs complémentaires rendent les images/formules en texte ; les notes pédagogiques sont signalées séparément.

## Diapositive 1

**Texte du support :**

```text
UNIVERSITY OF SCIENCE AND TECHNOLOGY HOUARI BOUMEDIENE
FACULTY OF COMPUTER SCIENCE
Course
Méthodes formelles pour GL
ING 5 en Soft.Eng
Dr MEKAHLIA Fatma Zohra
Associate Professor
Laboratoire de Modélisation, Vérification et Evaluation des Performances des systèmes
complexes (MOVEP)
Bureau 123
1
,,
Chapter 4:
Automates et systèmes de transitions
```

## Diapositive 2

**Texte du support :**

```text
INTRODUCTION
Lors du développement d’un logiciel, il ne suffit
pas de définir les données qu’il manipule et les
opérations qu’il réalise. Il faut également
comprendre comment son comportement évolue
au cours du temps, quelles actions sont
autorisées, dans quelles conditions un état peut
être atteint et quels comportements doivent être
interdits.
2
,,
Dr. F. MEKAHLIA
```

## Diapositive 3

**Texte du support :**

```text
INTRODUCTION
Prenons l’exemple d’un système de réservation
de places en ligne.
➔ Une demande de réservation peut être en
attente, confirmée ou rejetée.
➔ Une demande confirmée ne devrait pas être
confirmée une seconde fois
➔ et une demande rejetée ne devrait pas devenir
confirmée sans une nouvelle opération
explicitement prévue.
3
,,
Dr. F. MEKAHLIA
```

## Diapositive 4

**Texte du support :**

```text
INTRODUCTION
Comment représenter ces comportements de
manière précise ? Comment vérifier qu’une
transition est autorisée ? Comment détecter un
état qui ne devrait jamais être atteint ?
Les automates finis et les systèmes de
transitions permettent de répondre à ces
questions en représentant le système à travers
ses états et les transitions qui les relient.
4
,,
Dr. F. MEKAHLIA
```

## Diapositive 5

**Texte du support :**

```text
Modèles Formels à Base
d’automates
5
```

## Diapositive 6

**Texte du support :**

```text
AUTOMATE
Un automate est une machine abstraite utilisée
dans l’étude des langages formels. Le Terme
automate est un terme générique qui désigne de
nombreuses variantes :
1- Systèmes de transitions (étiquetées)
2- Structures de Kripke (étiquetés), ....
● Le comportement d’un automate est dirigé par
un mot fourni en entrée.
● un mot est une séquence ou suite de symboles
appelés alphabet.
6
```

## Diapositive 7

**Texte du support :**

```text
AUTOMATE
Le comportement d’un automate est dirigé par un
mot fourni en entrée.
un mot est une séquence ou suite de symboles
appelés alphabet.
L’automate prend un mot en entrée et démarre de
son état initial. Il parcourt le mot en utilisant les
transitions afin de déterminer, pour chaque lettre,
le prochain état à visiter.
Si, à la fin de la lecture, la machine est dans un
état accepteur ou final, on dit qu’elle accepte
l’entrée. Autrement, on dit qu’elle la rejette.
L’ensemble des entrées acceptées forme un
langage L, qui est le langage accepté par
l’automate.
7
```

## Diapositive 8

**Texte du support :**

```text
AUTOMATE
Un automate peut être déterministes ou non
déterministes.
Dans un automate déterministe, pour chaque état
et chaque symbole d'entrée, il existe au maximum
un seul état suivant (exactement un si l'automate
est complet). Autrement dit, il n'y a aucun choix à
faire : le comportement est déterminé.
8
```

## Diapositive 9

**Texte du support :**

```text
AUTOMATE
Dans un automate non déterministe, pour un
même état et un même symbole d'entrée, plusieurs
transitions peuvent être possibles. L'automate
peut donc avoir plusieurs états suivants possibles.
L’automate est dit fini s’il possède un nombre fini
d’états distincts.
9
```

## Diapositive 10

**Texte du support :**

```text
QU’EST-CE QU’UN ÉTAT ?
Un état décrit une situation possible d’un système
à un instant donné. Il caractérise les informations
pertinentes pour comprendre le comportement du
système et déterminer quelles actions peuvent être
exécutées.
Un état n’est donc pas nécessairement une seule
variable : il peut représenter une combinaison de
plusieurs valeurs.
10
```

## Diapositive 11

**Texte du support :**

```text
UN ÉTAT
Exemple : système de réservation
Considérons une demande de réservation. Son état peut
être représenté par une variable statut :
● EnAttente : la demande a été reçue, mais elle n’a
pas encore été traitée ;
● Confirmee : une place a été attribuée à la demande ;
● Rejetee : la demande n’a pas pu être acceptée
Ces états constituent une abstraction : on ne représente
pas ici tous les détails techniques du système, comme
l’identifiant de l’utilisateur, l’heure de la demande ou les
informations de paiement. 11
```

## Diapositive 12

**Texte du support :**

```text
ÉVÉNEMENT
Un événement est une occurrence qui peut déclencher une évolution du
système.
Dans notre application, les événements peuvent être :
● soumettre : l’utilisateur envoie une demande ;
● verifierDisponibilite : le système vérifie les places disponibles ;
● confirmer : le système confirme la réservation ;
● rejeter : le système refuse la demande ;
● annuler : une réservation confirmée est annulée, si cette fonctionnalité est
prévue.
Il faut distinguer l’état de l’événement : l’état décrit une situation, tandis que l’
événement correspond à une action ou à une occurrence susceptible de
provoquer un changement.
Par exemple, EnAttente est un état, alors que confirmer est un événement
12
```

## Diapositive 13

**Texte du support :**

```text
TRANSITION
Une transition représente le passage d’un état à un
autre, éventuellement à la suite d’un événement et
sous certaines conditions.
On peut la représenter ainsi :
Exemple :
Cette transition n’est autorisée que si une place est
disponible.
Une autre transition est possible lorsque toutes les
places sont déjà attribuées :
13
```

**Transcription complémentaire des éléments visuels :**

Notation : État courant — événement → Nouvel état.
Exemple : EnAttente — place disponible → Confirmee.
La transition de rejet est explicitée à la page 28.

![Support original — chapitre 4, diapositive 13](../Chapitre-04/figures/chapitre-04-page-13.png)

## Diapositive 14

**Texte du support :**

```text
TRANSITION
Ainsi, une transition peut être associée à une
condition, appelée aussi garde, qui doit être
satisfaite pour que le changement d’état puisse
avoir lieu
14
```

## Diapositive 15

**Texte du support :**

```text
ÉTAT, ÉVÉNEMENT ET TRANSITION
15
Notion Signification Exemple
État Situation du système EnAttente
Événement Action ou occurrence confirmer
Condition (garde) Condition à satisfaire placesDisponibles > 0
Transition Changement d’état autorisé EnAttente → Confirmee
```

## Diapositive 16

**Texte du support :**

```text
SYSTÈME DE TRANSITIONS ÉTIQUETÉS (STE)
Un système de transitions étiquetées A est un
quadruplet A = <S; S0; E; R> où :
- S est un ensemble fini d’états,
- S0 S est l’ensemble des états initiaux,
- E est un ensemble fini d’étiquettes (noms
d’actions ou d’événements),
- R S x E x S est l’ensemble de transitions
étiquetées,
16
```

**Transcription complémentaire des éléments visuels :**

A = ⟨S, S0, E, R⟩
S0 ⊂ S.
R ⊂ S × E × S.

![Support original — chapitre 4, diapositive 16](../Chapitre-04/figures/chapitre-04-page-16.png)

**Note de lecture / correction :** Le support utilise le signe ⊂ pour exprimer l'inclusion. On rencontre aussi la convention ⊆ ; l'idée essentielle est que les états initiaux sont des états du système et que les transitions sont des triplets état/action/état.

## Diapositive 17

**Texte du support :**

```text
AUTOMATES FINIS : DÉFINITION ET REPRÉSENTATION
Un automate fini est un modèle mathématique qui
représente un système possédant un nombre fini d’
états et des transitions entre ces états.
Dans sa forme classique, un automate fini
déterministe est défini par le tuple :
17
```

**Transcription complémentaire des éléments visuels :**

Tuple affiché : A = (Q, Σ, δ, q0, F).

![Support original — chapitre 4, diapositive 17](../Chapitre-04/figures/chapitre-04-page-17.png)

## Diapositive 18

**Texte du support :**

```text
AUTOMATES FINIS : DÉFINITION ET REPRÉSENTATION
où :
● Q : ensemble fini des états ;
● Σ: alphabet des événements ou symboles
d’entrée ;
● δ: fonction de transition ;
● q_0 : état initial ;
● F : ensemble des états finaux.
Pour un automate déterministe classique, la
fonction de transition est :
18
```

**Transcription complémentaire des éléments visuels :**

Fonction de transition affichée : δ : Q × Σ → Q.

![Support original — chapitre 4, diapositive 18](../Chapitre-04/figures/chapitre-04-page-18.png)

**Note de lecture / correction :** Cette fonction totale correspond au cas déterministe complet. La page 8 distingue justement l'automate déterministe éventuellement incomplet, où au plus une transition est définie par couple état/symbole.

## Diapositive 19

**Texte du support :**

```text
AUTOMATES FINIS : DÉFINITION ET REPRÉSENTATION
Elle associe à chaque état et à chaque symbole
d’entrée un état suivant.
Cette définition classique est utile pour
comprendre les automates finis. Pour la
modélisation de logiciels, on utilise également des
automates d’états avec des transitions
conditionnelles et des systèmes de transitions plus
généraux.
19
```

## Diapositive 20

**Texte du support :**

```text
REPRÉSENTATION GRAPHIQUE
Un automate est généralement représenté par un
graphe orienté :
● les sommets représentent les états ;
● les flèches représentent les transitions ;
● les étiquettes des flèches indiquent les
événements ou conditions ;
● une flèche entrante sans origine visible désigne
l’état initial ;
● les états finaux sont généralement représentés
par un double cercle dans les automates
classiques.
20
```

## Diapositive 21

**Texte du support :**

```text
REPRÉSENTATION GRAPHIQUE
●
21
```

**Transcription complémentaire des éléments visuels :**

Schéma : une flèche Début entre dans l'état En attente.
En attente — Place disponible → Confirmée.
En attente — Aucune place → Rejetée.
Confirmée et Rejetée sont représentées par des doubles cercles.

![Support original — chapitre 4, diapositive 21](../Chapitre-04/figures/chapitre-04-page-21.png)

## Diapositive 22

**Texte du support :**

```text
AUTOMATE DÉTERMINISTE ET NON DÉTERMINISTE
Dans un automate déterministe, pour un état donné et un
événement donné, il existe au plus une transition possible
vers un état suivant.
Dans un automate non déterministe, plusieurs transitions
peuvent être possibles pour un même état et un même
événement. Le modèle peut alors représenter plusieurs
évolutions possibles.
Il est important de noter que le non-déterminisme ne
signifie pas automatiquement qu’il existe des probabilités. Il
indique seulement que plusieurs évolutions sont possibles.
Pour représenter la probabilité de chaque évolution, il faut
utiliser un modèle probabiliste.
22
```

## Diapositive 23

**Texte du support :**

```text
QUAND UTILISER UN AUTOMATE FINI ?
Les automates sont particulièrement utiles pour
modéliser :
● le cycle de vie d’une demande ;
● les états d’une commande dans un commerce
électronique ;
● l’authentification d’un utilisateur ;
● les états d’un protocole de communication ;
● les phases d’une tâche dans un système logiciel.
Ils sont faciles à visualiser et à simuler. Cependant,
lorsque le comportement dépend de plusieurs
composants qui évoluent simultanément, un modèle
plus général peut être nécessaire.
23
```

## Diapositive 24

**Texte du support :**

```text
ÉTATS INITIAUX, ÉTATS TERMINAUX ET TRANSITIONS
L’état initial est l’état dans lequel le système se trouve au début de son
exécution.
Dans le système de réservation, on peut distinguer deux niveaux :
● l’état initial du système global : aucune demande n’a encore été traitée ;
● l’état initial d’une demande : la demande n’a pas encore été soumise.
Pour notre modèle du cycle de vie d’une demande, nous choisissons
EnAttente comme état initial, en considérant que la demande vient d’être
soumise et enregistrée.
Le choix de l’état initial dépend donc de la frontière du système étudié. Si l’on
veut modéliser le processus depuis l’action de l’utilisateur, on peut ajouter un état
NonSoumise et une transition vers EnAttente.
24
```

## Diapositive 25

**Texte du support :**

```text
ÉTATS INITIAUX, ÉTATS TERMINAUX ET TRANSITIONS
Un état intermédiaire est un état par lequel le système peut passer
sans que le processus soit terminé.
Par exemple, une demande peut passer par les états suivants :
Soumise → EnAttente → EnCoursDeTraitement →
Confirmee
L’état EnCoursDeTraitement permet de représenter une étape
supplémentaire entre la réception de la demande et la décision
finale.
Les états intermédiaires sont utiles lorsque le processus contient
plusieurs étapes, des validations ou des interactions avec d’autres
composants.
25
```

## Diapositive 26

**Texte du support :**

```text
ÉTATS INITIAUX, ÉTATS TERMINAUX ET TRANSITIONS
Un état terminal représente un état dans lequel le processus étudié est
considéré comme terminé.
Dans notre exemple, on peut considérer que les états terminaux sont :
● Confirmee ;
● Rejetee.
Une fois la demande confirmée ou rejetée, le processus de traitement initial
est terminé.
Attention : un état terminal n’est pas nécessairement un état sans transition
dans tous les types de systèmes. Dans notre modèle simplifié, il n’a pas de
transition sortante. Dans un système plus complet, une réservation
confirmée pourrait ensuite être annulée, ce qui nécessiterait de représenter
un nouveau comportement.
26
```

## Diapositive 27

**Texte du support :**

```text
Proposition atomique
Proposition atomique est Une proposition atomique
est une variable qui prend l’une des valeurs vrai ou
faux.
27
```

## Diapositive 28

**Texte du support :**

```text
CONDITIONS DE TRANSITION
Une transition peut être soumise à une condition
logique, appelée garde.
Exemple :
La transition est autorisée si le nombre de places
disponibles est strictement positif.
À l’inverse :
28
```

**Transcription complémentaire des éléments visuels :**

Une transition peut être soumise à une condition logique, appelée garde.
EnAttente — [placesDisponibles > 0] → Confirmee.
La transition est autorisée si le nombre de places disponibles est strictement positif.
À l'inverse : EnAttente — [placesDisponibles = 0] → Rejetee.

![Support original — chapitre 4, diapositive 28](../Chapitre-04/figures/chapitre-04-page-28.png)

## Diapositive 29

**Texte du support :**

```text
CONDITIONS DE TRANSITION
Dans ce modèle, la disponibilité détermine la
décision.
Ces deux conditions sont complémentaires si le
nombre de places disponibles est toujours un entier
positif ou nul. Il faut néanmoins veiller à ce que le
modèle soit complet : toute situation pertinente doit
avoir une évolution définie, sauf si le blocage est
intentionnel.
29
```

## Diapositive 30

**Texte du support :**

```text
INVARIANTS ASSOCIÉS AUX ÉTATS
Un invariant est une propriété qui doit rester vraie
dans tous les états considérés comme valides du
système.
Pour la réservation, nous pouvons définir :
30
```

**Transcription complémentaire des éléments visuels :**

Invariant affiché : 0 ≤ placesDisponibles ≤ capacite.

![Support original — chapitre 4, diapositive 30](../Chapitre-04/figures/chapitre-04-page-30.png)

## Diapositive 31

**Texte du support :**

```text
CONDITIONS DE TRANSITION
Si chaque réservation confirmée consomme
exactement une place et qu’aucune place n’est
réservée autrement, nous pouvons également écrire
:
Cette propriété doit être adaptée si le système
comporte des annulations, des réservations
temporaires ou des places bloquées.
31
```

**Transcription complémentaire des éléments visuels :**

Invariant de conservation affiché : placesDisponibles + reservationsConfirmees = capacite.

![Support original — chapitre 4, diapositive 31](../Chapitre-04/figures/chapitre-04-page-31.png)

## Diapositive 32

**Texte du support :**

```text
Systèmes de Transitions
32
```

## Diapositive 33

**Texte du support :**

```text
SYSTÈMES DE TRANSITIONS ET TRACES D’EXÉCUTION
Les automates classiques sont utiles pour
représenter le cycle de vie d’un processus. Les
systèmes de transitions offrent un cadre plus
général pour décrire les évolutions possibles d’un
système logiciel.
Définition formelle: Un système de transitions peut être défini par
le triplet :
33
```

**Transcription complémentaire des éléments visuels :**

Triplet affiché : T = (S, →, S0).

![Support original — chapitre 4, diapositive 33](../Chapitre-04/figures/chapitre-04-page-33.png)

## Diapositive 34

**Texte du support :**

```text
SYSTÈMES DE TRANSITIONS ET TRACES D’EXÉCUTION
où :
● S: est l’ensemble des états possibles ;
● : est la relation de transition entre les états ;
● S_0: est l’ensemble des états initiaux.
La relation de transition peut être écrite:
Cette notation signifie que le système peut passer de l’état s à l’état s'.
Contrairement à la définition classique d’un automate fini, un système de
transitions n’exige pas nécessairement un alphabet d’entrée explicite ni une
fonction de transition déterministe. Les transitions peuvent être décrites
par des actions, des événements ou des conditions.
34
```

**Transcription complémentaire des éléments visuels :**

→ est la relation de transition entre les états.
Une transition s'écrit s → s'.

![Support original — chapitre 4, diapositive 34](../Chapitre-04/figures/chapitre-04-page-34.png)

## Diapositive 35

**Texte du support :**

```text
trace d’exécution
Qu’est-ce qu’une trace d’exécution ?
Une trace d’exécution est une séquence d’états successifs reliés par des transitions autorisées.
Par exemple :
E A C
Cette trace représente une demande qui est en attente, entre en traitement, puis est confirmée.
Une autre trace possible est :
E A R
Elle représente une demande rejetée.
35
```

**Transcription complémentaire des éléments visuels :**

Traces illustrées : E → A → C et E → A → R.
E : demande en attente ; A : demande en traitement ; C : confirmée ; R : rejetée.

![Support original — chapitre 4, diapositive 35](../Chapitre-04/figures/chapitre-04-page-35.png)

## Diapositive 36

**Texte du support :**

```text
trace d’exécution
En revanche, la séquence :
E C
1. n’est pas une trace valide du modèle précédent,
car aucune transition directe entre E et C n’a
été définie.
2. Une trace peut être finie ou infinie. Dans les
systèmes qui modélisent un logiciel en
fonctionnement continu, il est souvent utile d’
étudier les traces infinies afin de vérifier des
propriétés portant sur toute l’exécution.
36
```

**Transcription complémentaire des éléments visuels :**

Séquence illustrée comme non valide dans ce modèle : E → C.

![Support original — chapitre 4, diapositive 36](../Chapitre-04/figures/chapitre-04-page-36.png)

**Note de lecture / correction :** Cette invalidité dépend du modèle avec l'étape intermédiaire A. Elle ne doit pas être appliquée au modèle simplifié de la page 21, qui comporte justement une transition directe de l'attente vers la confirmation.

## Diapositive 37

**Texte du support :**

```text
Pourquoi les traces sont-elles importantes ?
Les traces permettent de :
1. comprendre les scénarios d’exécution possibles ;
2. identifier les transitions manquantes ;
3. repérer les séquences d’événements interdites ;
4. analyser le comportement d’un système avant son
implémentation ;
5. comprendre un contre-exemple produit par un outil de
vérification.
Par exemple, si une réservation est confirmée alors
qu’aucune place n’est disponible, la trace qui mène à cette
confirmation peut révéler une erreur dans les règles de
transition ou dans la gestion de la disponibilité.
37
```

## Diapositive 38

**Texte du support :**

```text
ACCESSIBILITÉ DES ÉTATS
Un état s est dit accessible depuis un état initial si
le système peut atteindre (s) en exécutant zéro, une
ou plusieurs transitions autorisées.
Autrement dit, un état est accessible s’il existe une
trace qui relie un état initial à cet état.
Si s_0 est l’état initial, on peut écrire :
Le symbole * désigne une séquence de zéro ou
plusieurs transitions. 38
```

**Transcription complémentaire des éléments visuels :**

Notation affichée : s0 →* s.
→* représente zéro, une ou plusieurs transitions.

![Support original — chapitre 4, diapositive 38](../Chapitre-04/figures/chapitre-04-page-38.png)

## Diapositive 39

**Texte du support :**

```text
ACCESSIBILITÉ DES ÉTATS
Un état initial est donc accessible depuis lui-même,
même si aucune transition n’a encore été exécutée.
Pourquoi rechercher les états inaccessibles ?
Un état inaccessible peut révéler :
● une erreur dans la définition des transitions ;
● une condition de garde impossible à satisfaire ;
● un état inutile dans le modèle ;
● un comportement qui a été prévu mais qui ne peut jamais
se produire.
39
```

## Diapositive 40

**Texte du support :**

```text
ACCESSIBILITÉ ET ÉTATS INTERDITS
L’analyse d’accessibilité permet de vérifier qu’un
état interdit ne peut pas être atteint.
Par exemple, définissons un état D qui représente
une double attribution de la même place.
L’objectif est de vérifier :
40
```

**Transcription complémentaire des éléments visuels :**

Propriété affichée : ∀s ∈ Reach(S0), s ≠ D.
Forme équivalente : D ∉ Reach(S0).

![Support original — chapitre 4, diapositive 40](../Chapitre-04/figures/chapitre-04-page-40.png)

## Diapositive 41

**Texte du support :**

```text
ACCESSIBILITÉ ET ÉTATS INTERDITS
où désigne l’ensemble des états
accessibles depuis les états initiaux.
Si D est accessible, le modèle admet au moins une
exécution conduisant à une double attribution. Il
faut alors analyser le chemin qui y mène et corriger
le modèle ou les règles du système.
41
```

**Transcription complémentaire des éléments visuels :**

Notation affichée : Reach(S0), ensemble des états accessibles depuis les états initiaux.

![Support original — chapitre 4, diapositive 41](../Chapitre-04/figures/chapitre-04-page-41.png)

## Diapositive 42

**Texte du support :**

```text
Merci ☺
42,,
```


# Chapitre 5 — Réseaux de Petri

Dr MEKAHLIA Fatma Zohra · Lecture du 24 novembre 2026.

Source : [Google Classroom](https://classroom.google.com/c/ODg4NjEyMTk1OTQx), document « Chapitre 05 Réseaux de Petri.pdf », 62 diapositives. Texte lu dans le lecteur Edge ; chaque capture conserve les formules et schémas que le texte accessible peut omettre. Le PDF ci-joint est une compilation des captures de lecture, pas le fichier original téléchargé.

[PDF des 62 diapositives](../Chapitre-05/diapositives-captures.pdf)

## Diapositive 1

UNIVERSITY OF SCIENCE AND TECHNOLOGY HOUARI BOUMEDIENE
FACULTY OF COMPUTER SCIENCE
Course
Méthodes formelles pour GL
ING 5 en Soft.Eng
Dr MEKAHLIA Fatma Zohra
Associate Professor
Laboratoire de Modélisation, Vérification et Evaluation des Performances des systèmes
complexes (MOVEP)
Bureau 123
1
,,
Chapter 5:
Réseaux de Petri

![Diapositive 1 — texte, formule et schéma originaux](../Chapitre-05/figures/page-01.png)

## Diapositive 2

INTRODUCTION
🞆 Le modèle de réseaux de Petri (RdP) a été crée
en 1962, par C. A. Petri, afin de modéliser la
composition et la communication entre les
processus d'un système.
🞆 L'idée essentielle : le réseau de Petri ne
représente pas uniquement les états successifs
d'un système. Il permet également de
représenter les ressources disponibles, les
conditions nécessaires à l'exécution des
opérations et les interactions entre plusieurs
activités. 2
,,
Dr. F. MEKAHLIA

![Diapositive 2 — texte, formule et schéma originaux](../Chapitre-05/figures/page-02.png)

## Diapositive 3

INTRODUCTION
A l'aide des réseaux de Petri on peut représenter les concepts de:
1. Le parallélisme: Le parallélisme signifie que plusieurs activités peuvent être exécutées
indépendamment les unes des autres, sans qu'une activité ait besoin d'attendre la fin de
l'autre.
2. La synchronisation: La synchronisation signifie que plusieurs activités doivent se
coordonner pour qu'une opération puisse être exécutée.
3. Le choix non déterministe: Le choix non déterministe signifie que plusieurs transitions
peuvent être possibles à partir d'un même état, sans que le modèle impose laquelle sera
choisie et le choix dépendra de l'exécution du système.
.4. Le partage de ressources: Le partage de ressources signifie que plusieurs processus
utilisent une même ressource, qui peut être limitée ou disponible en quantité déterminée.
3
,,
Dr. F. MEKAHLIA

![Diapositive 3 — texte, formule et schéma originaux](../Chapitre-05/figures/page-03.png)

## Diapositive 4

INTRODUCTION
5. La communication: La communication représente l'échange d'informations ou de
messages entre plusieurs processus.
6. La causalité: La causalité représente la relation entre un événement et les événements
qu'il rend possibles. Autrement dit, un événement peut être la cause d'un autre événement.
4
,,
Dr. F. MEKAHLIA

![Diapositive 4 — texte, formule et schéma originaux](../Chapitre-05/figures/page-04.png)

## Diapositive 5

INTRODUCTION
Les réseaux de Petri présentent plusieurs avantages :
- Une représentation graphique intuitive : ils permettent de
visualiser les différents composants d'un système ainsi que son
fonctionnement et leurs interactions.
- La vérification de propriétés structurelles et comportementales
: ils permettent notamment de vérifier :
1- l'absence de blocage du système.
2- la possibilité de ramener le système à son état initial.
3- la disponibilité permanente des fonctionnalités du système.
- L'utilisation de différentes approches mathématiques : la
vérification de ces propriétés peut s'appuyer sur plusieurs outils
théoriques, notamment la théorie des graphes, la théorie des
langages et l'algèbre linéaire.
5
,,
Dr. F. MEKAHLIA

![Diapositive 5 — texte, formule et schéma originaux](../Chapitre-05/figures/page-05.png)

## Diapositive 6

SYNTAXE DES RÉSEAUX DE PETRI
Définition formelle
Un réseau de Petri classique est un graphe biparti orienté.
Il est défini par le quadruplet : RN=(P,T,Pre,Post). où :
● P : ensemble fini des places. P={P1, P2, ... , Pn}
● T : ensemble fini des transitions. T={T1, T2, ..., Tn}
● Pre : fonction de précondition qui définit les arcs entrants: TxP
● Post : fonction de postcondition qui définit les arcs sortants: TxP
Les places et les transitions sont deux ensembles disjoints :
Les arcs relient uniquement une place à une transition ou une transition à une place.
Il n'existe pas d'arc direct entre deux places ou entre deux transitions dans un réseau de
Petri classique.
Les arcs qui relient les places aux transitions (conditions nécessaires: sont les préconditions)
et les transitions aux places (résultats produits: sont les post conditions). 6
Dr. F. MEKAHLIA

![Diapositive 6 — texte, formule et schéma originaux](../Chapitre-05/figures/page-06.png)

## Diapositive 7

SYNTAXE DES RÉSEAUX DE PETRI
il convient aussi qu'un arc possède un poids avec la valeur entière 1; de façon
générale, le poids peut être supérieur à 1, mais dans ce cas le poids devra être
explicitement indiqué sur l'arc.
7
Dr. F. MEKAHLIA

![Diapositive 7 — texte, formule et schéma originaux](../Chapitre-05/figures/page-07.png)

## Diapositive 8

8
Dr. F. MEKAHLIA

![Diapositive 8 — texte, formule et schéma originaux](../Chapitre-05/figures/page-08.png)

## Diapositive 9

LES ÉLÉMENTS CONSTITUTIFS D'UN RÉSEAU DE
PETRI
1-Les places: Une place est représentée par un
cercle. Elle représente une condition, une situation
ou une ressource du système.
Exemples dans notre projet :
● PlacesDisponibles
● DemandesEnAttente
● ReservationsConfirmees
● DemandesRejetees
Une place peut contenir zéro, un ou plusieurs
jetons.
9
Dr. F. MEKAHLIA

![Diapositive 9 — texte, formule et schéma originaux](../Chapitre-05/figures/page-09.png)

## Diapositive 10

LES ÉLÉMENTS CONSTITUTIFS D'UN RÉSEAU DE
PETRI
2- Les transitions: Une transition est représentée
par un rectangle ou une barre.
Elle représente un événement ou une opération qui
modifie le marquage du réseau.
Exemples :
● ConfirmerReservation
● RejeterDemande
● AnnulerReservation
● SoumettreDemande
Dr. F. MEKAHLIA 10

![Diapositive 10 — texte, formule et schéma originaux](../Chapitre-05/figures/page-10.png)

## Diapositive 11

LES ÉLÉMENTS CONSTITUTIFS D'UN RÉSEAU DE
PETRI
3- Les arcs (Arcs): Les arcs sont des flèches orientées qui
relient les places et les transitions.
Il existe deux types d'arcs :
Arc entrant : place vers transition.
Il indique une condition ou une ressource nécessaire à
l'exécution de la transition.
Arc sortant : transition vers place.
Il indique où les jetons sont produits après le franchissement.
11
Dr. F. MEKAHLIA

![Diapositive 11 — texte, formule et schéma originaux](../Chapitre-05/figures/page-11.png)

## Diapositive 12

LES ÉLÉMENTS CONSTITUTIFS D'UN RÉSEAU DE
PETRI
4- Les jetons (Tokens): Un jeton est représenté par un point dans une
place.
Il représente une ressource ou une condition disponible.
Dans notre projet :
● Un jeton dans PlacesDisponibles représente une place libre.
● Un jeton dans DemandesEnAttente représente une demande à
traiter.
● Un jeton dans ReservationsConfirmees représente une
réservation confirmée.
Attention : dans ce modèle, les jetons représentent des unités de
réservation et non directement des identifiants d'utilisateurs.
12
Dr. F. MEKAHLIA

![Diapositive 12 — texte, formule et schéma originaux](../Chapitre-05/figures/page-12.png)

## Diapositive 13

LES ÉLÉMENTS CONSTITUTIFS D'UN RÉSEAU DE
PETRI
5- Le marquage (Marking): Le marquage représente la
distribution des jetons dans les différentes places à un instant
donné.
On le note :
où M( P) représente le nombre de jetons présents dans la place
p.
Le marquage initial est noté
Le marquage peut être représenté par un vecteur:
13
Dr. F. MEKAHLIA

![Diapositive 13 — texte, formule et schéma originaux](../Chapitre-05/figures/page-13.png)

## Diapositive 14

LES ÉLÉMENTS CONSTITUTIFS D'UN RÉSEAU DE
PETRI
Pour une place p, M(p) représente le nombre de marques
ou de jetons dans la place p, Le marquage est représenté
par des points noirs à l'intérieur de la place.
Une place contient n jetons cela signifie par exemple la
disponibilité de n ressources, n processus attendent
d'entrer en section critique, ...
14
Dr. F. MEKAHLIA

![Diapositive 14 — texte, formule et schéma originaux](../Chapitre-05/figures/page-14.png)

## Diapositive 15

LES ÉLÉMENTS CONSTITUTIFS D'UN RÉSEAU DE
PETRI
Exemple :
Considérons un événement avec trois places
disponibles et deux demandes en attente.
L'ordre des composantes est :
15
Dr. F. MEKAHLIA

![Diapositive 15 — texte, formule et schéma originaux](../Chapitre-05/figures/page-15.png)

## Diapositive 16

MODÉLISATION PAR RÉSEAU DE PETRI
● Un réseau de Petri utilise des places et des jetons
pour représenter les conditions et les ressources.
Dans notre projet, on peut représenter :
● Une place contenant les jetons des places
disponibles.
● Une place contenant les demandes en attente.
● Une place contenant les réservations confirmées.
● Une transition qui consomme une demande et une
place disponible pour produire une réservation
confirmée.
16
Dr. F. MEKAHLIA

![Diapositive 16 — texte, formule et schéma originaux](../Chapitre-05/figures/page-16.png)

## Diapositive 17

MODÉLISATION PAR RÉSEAU DE PETRI
Le réseau répond à des questions supplémentaires :
● Combien de places sont disponibles ?
● Combien de demandes sont en attente ?
● Une opération dispose-t-elle des ressources
nécessaires ?
● Deux opérations peuvent-elles être exécutées
simultanément ?
● Une ressource peut-elle être consommée deux
fois ?
17
Dr. F. MEKAHLIA

![Diapositive 17 — texte, formule et schéma originaux](../Chapitre-05/figures/page-17.png)

## Diapositive 18

RÈGLE DE FRANCHISSEMENT D'UNE
TRANSITION
Une transition est franchissable ou sensibilisée
lorsque toutes les conditions nécessaires sont
satisfaites.
Dans un réseau de Petri classique, une transition t
est franchissable si :
Autrement dit, chaque place d'entrée doit contenir
suffisamment de jetons pour permettre le
déclenchement.
18
Dr. F. MEKAHLIA

![Diapositive 18 — texte, formule et schéma originaux](../Chapitre-05/figures/page-18.png)

## Diapositive 19

RÈGLE DE FRANCHISSEMENT D'UNE
TRANSITION
Que se passe-t-il lors du franchissement ?
Le franchissement d'une transition entraîne deux
opérations :
1. Les jetons nécessaires sont retirés des places
d'entrée.
2. Les jetons produits sont ajoutés aux places de
sortie.
La règle de calcul du nouveau marquage est :
Le franchissement de la transition t est noté :
19
Dr. F. MEKAHLIA

![Diapositive 19 — texte, formule et schéma originaux](../Chapitre-05/figures/page-19.png)

## Diapositive 20

RÈGLE DE FRANCHISSEMENT D'UNE
TRANSITION
Exemple : confirmation d'une réservation
Supposons :
● Une place disponible.
● Une demande en attente.
● Aucune réservation confirmée.
Le marquage initial est :
20
Dr. F. MEKAHLIA

![Diapositive 20 — texte, formule et schéma originaux](../Chapitre-05/figures/page-20.png)

## Diapositive 21

RÈGLE DE FRANCHISSEMENT D'UNE
TRANSITION
La transition t2: ConfirmerReservation :
● Consomme un jeton de PlacesDisponibles.
● Consomme un jeton de DemandesEnAttente.
● Produit un jeton dans
ReservationsConfirmees.
21
Dr. F. MEKAHLIA

![Diapositive 21 — texte, formule et schéma originaux](../Chapitre-05/figures/page-21.png)

## Diapositive 22

RÈGLE DE FRANCHISSEMENT D'UNE
TRANSITION
● Après le franchissement :
Interprétation :
● Il ne reste aucune place disponible.
● Il ne reste aucune demande en attente.
● Une réservation est confirmée.
22
Dr. F. MEKAHLIA

![Diapositive 22 — texte, formule et schéma originaux](../Chapitre-05/figures/page-22.png)

## Diapositive 23

RÈGLE DE FRANCHISSEMENT D'UNE
TRANSITION
Exemple : transition non franchissable
Supposons maintenant :
Il n'existe aucune place disponible.
La transition ConfirmerReservation nécessite un jeton dans
PlacesDisponibles.
Elle ne peut donc pas être franchie.
C'est le réseau lui-même qui empêche la consommation d'une
ressource inexistante.
C'est l'un des intérêts majeurs des réseaux de Petri : les conditions
d'exécution sont représentées graphiquement et leur respect est lié à la
règle de franchissement.
23
Dr. F. MEKAHLIA

![Diapositive 23 — texte, formule et schéma originaux](../Chapitre-05/figures/page-23.png)

## Diapositive 24

MATRICES D’INCIDENCE AVANT ET
ARRIÈRE
- La fonction Pre peut être définie par une matrice
n × m, appelée matrice d'incidence avant,
comme suit: Pre(i, j) = Pre(pi,tj)
- La fonction Post peut être définie par une
matrice n × m, appelée matrice d'incidence
arrière, comme suit: Post(i, j) = Post(pi ,tj)
- La Matrice d'incidence C est alors définie par :
C = Post − Pre
24
Dr. F. MEKAHLIA

![Diapositive 24 — texte, formule et schéma originaux](../Chapitre-05/figures/page-24.png)

## Diapositive 25

MATRICES D’INCIDENCE AVANT ET
ARRIÈRE
25
Dr. F. MEKAHLIA

![Diapositive 25 — texte, formule et schéma originaux](../Chapitre-05/figures/page-25.png)

## Diapositive 26

MATRICES D’INCIDENCE AVANT ET
ARRIÈRE
26
Dr. F. MEKAHLIA

![Diapositive 26 — texte, formule et schéma originaux](../Chapitre-05/figures/page-26.png)

## Diapositive 27

MATRICES D’INCIDENCE AVANT ET
ARRIÈRE
C = Post − Pre
27
Dr. F. MEKAHLIA

![Diapositive 27 — texte, formule et schéma originaux](../Chapitre-05/figures/page-27.png)

## Diapositive 28

SÉQUENCE DE FRANCHISSEMENT
Soit σ = t1 t2 . . .tp une séquence de transitions, si
on a:
M0[t1>M1, M1[t2>M2, . . . , Mp−1[tp>Mp
alors :
t1t2 . . .tp est appelée séquence de
franchissement, qu'on note par M0[σ>Mp.
28
Dr. F. MEKAHLIA

![Diapositive 28 — texte, formule et schéma originaux](../Chapitre-05/figures/page-28.png)

## Diapositive 29

VECTEUR CARACTÉRISTIQUE
Soit une séquence σ de franchissements réalisable
à partir d'un marquage Mi, le vecteur
caractéristique S est le vecteur colonne de
dimension m (m étant le nombre de transitions du
RdP), dont la composante i correspond au nombre
de franchissements de la transition ti dans la
séquence σ.
Pour une séquence donnée, la connaissance du
vecteur caractéristique et de la matrice d'incidence
permet de déterminer l'évolution du marquage du
RdP. Pour
la séquence de transition σ = t1t2t1 dont le vecteur
caractéristique est S = (2, 1, 0) on aura:
29
Dr. F. MEKAHLIA

![Diapositive 29 — texte, formule et schéma originaux](../Chapitre-05/figures/page-29.png)

## Diapositive 30

VECTEUR CARACTÉRISTIQUE
30
Dr. F. MEKAHLIA

![Diapositive 30 — texte, formule et schéma originaux](../Chapitre-05/figures/page-30.png)

## Diapositive 31

VECTEUR CARACTÉRISTIQUE
Un Marquage est dit marquage accessible s'il
existe une séquence de franchissement σ tel que
M0[σ>M.
L'ensemble des marquages accessibles à partir du
marquage M0 est Noté M0[>
Dans l'exemple précédent, le marquage initial est
M0 = (1, 0, 0, 1). La transition t1 est sensibilisée,
les transitions t2 et t3 ne sont pas franchissables.
Le tir de la transition t1 consomme le jeton de p1 et
produira un jeton qui sera déposé dans p2.
On obtient donc le marquage M0 = (0, 1, 0, 1). 31
Dr. F. MEKAHLIA

![Diapositive 31 — texte, formule et schéma originaux](../Chapitre-05/figures/page-31.png)

## Diapositive 32

GRAPHE DE MARQUAGES
Le graphe de marquages permet de représenter les différentes
configurations possibles d'un réseau de Petri et leur évolution.
Il est construit à partir du marquage initial M0.
Il s'agit d'un graphe orienté dans lequel :
● Chaque sommet représente un marquage possible.
● Chaque arc représente le franchissement d'une transition.
● Les arcs sont étiquetés par les transitions qui provoquent
les changements de marquage.
On peut le noter :
Avec :
● V : ensemble des marquages accessibles.
● E : ensemble des franchissements possibles entre ces
marquages.
32
Dr. F. MEKAHLIA

![Diapositive 32 — texte, formule et schéma originaux](../Chapitre-05/figures/page-32.png)

## Diapositive 33

GRAPHE DE MARQUAGES
Pourquoi construire ce graphe ?
Il permet de répondre à des questions importantes :
● Quels sont les états possibles du système ?
● Une situation incorrecte peut-elle être atteinte ?
● Le système peut-il se bloquer ?
● Une ressource peut-elle être consommée
plusieurs fois ?
● Toutes les opérations nécessaires peuvent-elles
être exécutées ?
33
Dr. F. MEKAHLIA

![Diapositive 33 — texte, formule et schéma originaux](../Chapitre-05/figures/page-33.png)

## Diapositive 34

VECTEUR CARACTÉRISTIQUE
=
34
Dr. F. MEKAHLIA

![Diapositive 34 — texte, formule et schéma originaux](../Chapitre-05/figures/page-34.png)

## Diapositive 35

GRAPHE DE MARQUAGES: LES PRINCIPALES
PROPRIÉTÉS DES GRAPHES DE MARQUAGES
L'analyse du graphe permet de vérifier plusieurs propriétés
importantes:
1- Accessibilité (Reachability): Un marquage M est accessible à partir
de M) s'il existe une séquence de franchissements permettant
d'atteindre ce marquage.
On note :
Intérêt : vérifier si une situation particulière, notamment
une situation incorrecte, peut se produire.
35
Dr. F. MEKAHLIA

![Diapositive 35 — texte, formule et schéma originaux](../Chapitre-05/figures/page-35.png)

## Diapositive 36

GRAPHE DE MARQUAGES: LES PRINCIPALES
PROPRIÉTÉS DES GRAPHES DE MARQUAGES
2- Bornitude (Boundedness) :
Un réseau est borné si le nombre de jetons dans chaque place reste
limité pour tous les marquages accessibles.
Un réseau est k-borné si :
pour toute place p.
Intérêt : garantir qu'une quantité de ressources ne peut pas
augmenter indéfiniment.
36
Dr. F. MEKAHLIA

![Diapositive 36 — texte, formule et schéma originaux](../Chapitre-05/figures/page-36.png)

## Diapositive 37

GRAPHE DE MARQUAGES: LES PRINCIPALES
PROPRIÉTÉS DES GRAPHES DE MARQUAGES
3- Sûreté (Safeness)
Un réseau est sûr si chaque place contient au maximum un jeton
dans tous les marquages accessibles. La sûreté correspond à un
réseau 1-borné.
Ce modèle permet de représenter l'exclusion mutuelle : une
seule activité peut posséder le verrou à un instant donné.
37
Dr. F. MEKAHLIA

![Diapositive 37 — texte, formule et schéma originaux](../Chapitre-05/figures/page-37.png)

## Diapositive 38

GRAPHE DE MARQUAGES: LES PRINCIPALES
PROPRIÉTÉS DES GRAPHES DE MARQUAGES
4- Conservation
La conservation signifie qu'une quantité totale de jetons reste
constante pendant les franchissements.
Dans notre projet, les places disponibles et les réservations
confirmées représentent deux catégories complémentaires d'une
même capacité.
On définit :
38
Dr. F. MEKAHLIA

![Diapositive 38 — texte, formule et schéma originaux](../Chapitre-05/figures/page-38.png)

## Diapositive 39

GRAPHE DE MARQUAGES: LES PRINCIPALES
PROPRIÉTÉS DES GRAPHES DE MARQUAGES
5- Vivacité (Liveness): La vivacité permet d'étudier si les
transitions du réseau peuvent continuer à être exécutées.
Un réseau est vivant si, à partir de tout marquage accessible,
chaque transition peut redevenir franchissable après une certaine
séquence de franchissements.
i.e: elle correspond à vérier qu'à tout instant le système conserve la
possibilité de reproduire toutes les actions.
Exemple :
Dans un système de gestion de ressources, une transition peut
rester définitivement bloquée si une ressource n'est jamais libérée.
Cela peut indiquer un problème de synchronisation ou un blocage. 39
Dr. F. MEKAHLIA

![Diapositive 39 — texte, formule et schéma originaux](../Chapitre-05/figures/page-39.png)

## Diapositive 40

GRAPHE DE MARQUAGES: LES PRINCIPALES
PROPRIÉTÉS DES GRAPHES DE MARQUAGES
6- Blocage (Deadlock)
Un blocage correspond à un marquage dans lequel aucune transition
n'est franchissable.
Formellement :
où Enabled(M,t) signifie que la transition t est franchissable dans le
marquage M.
40
Dr. F. MEKAHLIA

![Diapositive 40 — texte, formule et schéma originaux](../Chapitre-05/figures/page-40.png)

## Diapositive 41

GRAPHE DE MARQUAGES: LES PRINCIPALES
PROPRIÉTÉS DES GRAPHES DE MARQUAGES
7- Réversibilité
Un réseau est réversible si, à partir de chaque marquage accessible, il
est possible de revenir au marquage initial.
41
Dr. F. MEKAHLIA

![Diapositive 41 — texte, formule et schéma originaux](../Chapitre-05/figures/page-41.png)

## Diapositive 42

EXTENSIONS DES RÉSEAUX DE PETRI
Les réseaux de Petri classiques permettent de modéliser de
nombreux systèmes concurrents grâce aux places, aux
transitions et aux jetons.
Cependant, ils présentent certaines limites : certaines
propriétés ou opérations ne peuvent pas être représentées
directement, ou nécessitent des modèles complexes.
Pour dépasser ces limites, plusieurs extensions ont été
proposées afin de :
● Augmenter le pouvoir d'expression des réseaux de Petri.
● Représenter des comportements plus complexes.
● Simplifier et réduire la taille des modèles.
● Prendre en compte de nouvelles caractéristiques, comme
les données, le temps et les probabilités.
42
Dr. F. MEKAHLIA

![Diapositive 42 — texte, formule et schéma originaux](../Chapitre-05/figures/page-42.png)

## Diapositive 43

EXTENSIONS DES RÉSEAUX DE PETRI
Exemple :
Dans notre système de réservation, nous voulons réaliser deux
opérations :
● Confirmer une réservation lorsqu'une place est disponible.
● Rejeter une réservation lorsqu'il ne reste aucune place.
Le réseau de Petri classique permet facilement de représenter la
consommation d'un jeton lorsqu'une place est disponible.
Mais une difficulté apparaît : comment représenter la condition «
il ne reste aucune place disponible » ?
C'est ici qu'intervient une première extension : l'arc inhibiteur.
43
Dr. F. MEKAHLIA

![Diapositive 43 — texte, formule et schéma originaux](../Chapitre-05/figures/page-43.png)

## Diapositive 44

EXTENSIONS DES RÉSEAUX DE PETRI
Question : Dans notre système de réservation, nous avons deux
transitions :
● ConfirmerReservation : consomme un jeton de la place
PlacesDisponibles.
● RejeterReservation : doit être exécutée uniquement lorsqu'il
ne reste aucune place disponible.
Peut-on représenter directement cette deuxième condition avec un
réseau de Petri classique ?
44
Dr. F. MEKAHLIA

![Diapositive 44 — texte, formule et schéma originaux](../Chapitre-05/figures/page-44.png)

## Diapositive 45

EXTENSIONS DES RÉSEAUX DE PETRI: LES ARCS
INHIBITEURS
Dans un réseau de Petri classique, une transition est
franchissable lorsque toutes ses places d'entrée
contiennent suffisamment de jetons.
Autrement dit, le réseau permet de tester la présence
d'un certain nombre de jetons dans une place.
En revanche, il ne permet pas de tester directement
leur absence.
Cette opération est appelée test à zéro.
Le test à zéro consiste à vérifier qu'une place ne
contient aucun jeton.
45
Dr. F. MEKAHLIA

![Diapositive 45 — texte, formule et schéma originaux](../Chapitre-05/figures/page-45.png)

## Diapositive 46

VÉRIFIER LE CAS DE RÉSERVATION
SIMULTANÉE DE LA DERNIÈRE PLACE
Le réseau de Petri classique permet de modéliser et
de vérifier l'exclusion mutuelle lors de réservations
simultanées grâce au partage d'une ressource.
Cependant, il ne permet pas de tester directement
l'absence de jetons dans une place pour déclencher
explicitement une action de refus. Cette
fonctionnalité peut être représentée à l'aide des
arcs inhibiteurs.
l'absence de double réservation est une propriété de
sécurité que le RdP classique peut vérifier. Le test
explicite de disponibilité nulle est une
fonctionnalité supplémentaire apportée par les arcs
inhibiteurs.
46
Dr. F. MEKAHLIA

![Diapositive 46 — texte, formule et schéma originaux](../Chapitre-05/figures/page-46.png)

## Diapositive 47

PRINCIPE DE L'ARC INHIBITEUR
Dans un réseau classique, un arc entrant exige la
présence de jetons.
Un arc inhibiteur permet au contraire de représenter
une condition d'absence de jetons.
Il empêche le franchissement d'une transition lorsque la
place associée contient un nombre de jetons supérieur
ou égal au seuil défini, généralement un.
Ainsi :
● Si la place contient au moins un jeton : la transition
est bloquée.
● Si la place ne contient aucun jeton : la condition de
l'arc inhibiteur est satisfaite.
47
Dr. F. MEKAHLIA

![Diapositive 47 — texte, formule et schéma originaux](../Chapitre-05/figures/page-47.png)

## Diapositive 48

PRINCIPE DE L'ARC INHIBITEUR
48
Dr. F. MEKAHLIA

![Diapositive 48 — texte, formule et schéma originaux](../Chapitre-05/figures/page-48.png)

## Diapositive 49

PRINCIPE DE L'ARC INHIBITEUR
Exemple :
Considérons une place PlacesDisponibles qui représente le
nombre de places encore disponibles pour un événement.
Supposons que la capacité de l'événement soit de deux places.
Situation 1 : une place est encore disponible
Places disponibles —----------------------> 1 jeton
Confirmer (Possible)
Situation 2 : aucune place n'est disponible
Places disponibles —----------------------> 0 jeton
Rejeter (Possible)
49
Dr. F. MEKAHLIA

![Diapositive 49 — texte, formule et schéma originaux](../Chapitre-05/figures/page-49.png)

## Diapositive 50

PRINCIPE DE L'ARC INHIBITEUR
Un arc inhibiteur est représenté graphiquement par une flèche
terminée par un petit cercle. Il permet d'activer une transition
lorsque la place d'origine ne contient aucun jeton.
Il permet de représenter une condition d’absence de jetons dans une
place.
Il offre une capacité de modélisation supplémentaire par rapport aux
arcs classiques
50
Dr. F. MEKAHLIA

![Diapositive 50 — texte, formule et schéma originaux](../Chapitre-05/figures/page-50.png)

## Diapositive 51

PRINCIPE DE L'ARC INHIBITEUR
il autorise le franchissement d’une transition uniquement si la place
d’origine ne contient aucun jeton (ou, plus généralement, si son
marquage est inférieur à un seuil donné).
Il permet donc de modéliser des conditions qui dépendent de
l’absence d’un événement, d’une ressource ou d’un état.
Attention : l’arc inhibiteur ne consomme aucun jeton. Il
vérifie simplement une condition qui détermine si le
franchissement de la transition concernée est autorisé ou
bloqué. 51
Dr. F. MEKAHLIA

![Diapositive 51 — texte, formule et schéma originaux](../Chapitre-05/figures/page-51.png)

## Diapositive 52

PRINCIPE DE L'ARC INHIBITEUR
Comparaison entre réseau classique et réseau avec
arc inhibiteur :
52
Réseau classique Réseau avec arc inhibiteur
Teste la présence de jetons. Teste l'absence de jetons.
Une transition peut être activée si
les conditions d'entrée sont
satisfaites.
Une transition peut être activée si la
place reliée par l'arc inhibiteur est
vide.
Ne permet pas directement le test
à zéro.
Permet le test à zéro.
Dr. F. MEKAHLIA

![Diapositive 52 — texte, formule et schéma originaux](../Chapitre-05/figures/page-52.png)

## Diapositive 53

53
Besoins qui ne peuvent pas
être vérifiés par réseaux de
Petri classiques.
Limitation du réseau
classique
Extension
Rejeter une réservation si
aucune place n'est
disponible.
Impossible de tester
directement l'absence de
jetons.
Arcs inhibiteurs
Identifier les utilisateurs et les
réservations.
Les jetons sont
indistinguables dans le
modèle classique.
Réseaux colorés
Délai maximal de paiement. Le modèle classique ne
représente pas directement
les délais.
Réseaux temporisés
Étudier les délais et les
échecs de traitement.
Le modèle classique ne
représente pas directement
les durées probabilistes.
Réseaux stochastiques
Séparer réservation,
paiement et gestion des
places.
Un modèle complexe peut
devenir difficile à lire et à
maintenir
Réseaux hiérarchiques
Dr. F. MEKAHLIA

![Diapositive 53 — texte, formule et schéma originaux](../Chapitre-05/figures/page-53.png)

## Diapositive 54

SON RÔLE
54
Critères RDP classique RDP avec arcs
inhibiteurs
Vérifier la présence de
jetons.
oui oui
Vérifier l’absence de jetons. Pas directement oui
Tester si une place est vide. Pas directement oui
Modéliser une condition
négative.
Plus complexe Plus simple
Exprimer une condition de
blocage.
Avec des mécanismes
supplémentaires.
Directement
Dr. F. MEKAHLIA

![Diapositive 54 — texte, formule et schéma originaux](../Chapitre-05/figures/page-54.png)

## Diapositive 55

RÉSEAUX DE PETRI COLORÉS
(COLORED PETRI NETS)
Dans les réseaux colorés, les jetons peuvent
transporter des informations : identifiants, valeurs,
types ou données.
Exemple : Les jetons peuvent représenter les
demandes des utilisateurs :
● Demande de l'utilisateur A.
● Demande de l'utilisateur B.
● Demande de l'utilisateur C.
On peut ainsi représenter plusieurs demandes dans
une même place sans créer une place distincte pour
chaque utilisateur.
55
Dr. F. MEKAHLIA

![Diapositive 55 — texte, formule et schéma originaux](../Chapitre-05/figures/page-55.png)

## Diapositive 56

RÉSEAUX DE PETRI COLORÉS
(COLORED PETRI NETS)
Application : représenter les identifiants des
utilisateurs et suivre les demandes
individuellement.
Cette extension est particulièrement utile si l'on
veut aller au-delà du modèle simplifié où les jetons
représentent uniquement des quantités.
56
Dr. F. MEKAHLIA

![Diapositive 56 — texte, formule et schéma originaux](../Chapitre-05/figures/page-56.png)

## Diapositive 57

RÉSEAUX DE PETRI TEMPORELS (TIMED
PETRI NETS)
Les réseaux temporels ajoutent une dimension
temporelle.
Ils permettent de représenter :
● Les délais d'attente.
● La durée d'une opération.
● Les échéances.
● Les temporisations.
57
Dr. F. MEKAHLIA

![Diapositive 57 — texte, formule et schéma originaux](../Chapitre-05/figures/page-57.png)

## Diapositive 58

RÉSEAUX DE PETRI TEMPORELS (TIMED
PETRI NETS)
Exemple :
● Une place peut être temporairement réservée
pendant dix minutes.
● Si l'utilisateur ne confirme pas sa demande
dans ce délai, la réservation temporaire expire
et la place est libérée.
Application : systèmes temps réel, gestion des
délais et réservations temporaires.
58
Dr. F. MEKAHLIA

![Diapositive 58 — texte, formule et schéma originaux](../Chapitre-05/figures/page-58.png)

## Diapositive 59

RÉSEAUX DE PETRI STOCHASTIQUES
Les réseaux stochastiques introduisent des durées ou des événements
aléatoires.
Ils permettent d'étudier :
● Le temps moyen de traitement d'une demande.
● La probabilité qu'une demande soit abandonnée.
● La probabilité d'une surcharge du système.
● Les performances et la disponibilité du service.
Application : évaluation des performances et analyse de fiabilité.
59
Dr. F. MEKAHLIA

![Diapositive 59 — texte, formule et schéma originaux](../Chapitre-05/figures/page-59.png)

## Diapositive 60

RÉSEAUX DE PETRI HIÉRARCHIQUES
Les réseaux hiérarchiques permettent de décomposer un grand réseau
en plusieurs sous-réseaux.
Dans notre projet, on peut distinguer :
1. Gestion des demandes.
2. Gestion des places disponibles.
3. Gestion des confirmations.
4. Gestion des annulations.
Cette décomposition permet de mieux organiser la modélisation d'un
système complexe.
60
Dr. F. MEKAHLIA

![Diapositive 60 — texte, formule et schéma originaux](../Chapitre-05/figures/page-60.png)

## Diapositive 61

RÉFÉRENCES
- BOUKALA, Mohand Cherif. Vérification formelle,
support de cours, 9 février 2024.
- Winskel, G., & Nielsen, M. (1995). Models for
Concurrency. In S. Abramsky, D. M. Gabbay, &
T. S. E. Maibaum (Eds.), Handbook of Logic in
Computer Science, Volume 4: Semantic
Modelling. Oxford University Press.
61

![Diapositive 61 — texte, formule et schéma originaux](../Chapitre-05/figures/page-61.png)

## Diapositive 62

Merci
62,,

![Diapositive 62 — texte, formule et schéma originaux](../Chapitre-05/figures/page-62.png)


# Chapitre 6 — Logiques temporelles & technique de model-checking

Dr MEKAHLIA Fatma Zohra · Lecture du 3 décembre 2026.

Source : [Google Classroom](https://classroom.google.com/c/ODg4NjEyMTk1OTQx), publication du 28 novembre 2026, document « Chapitre 06 Logiques temporelles & Technique de Model-Checking.pdf », 102 diapositives. Le support a été lu dans le lecteur Edge connecté et chaque page a été capturée depuis le lecteur. Le PDF ci-joint assemble ces captures ; ce n’est pas le fichier original téléchargé.

**Note de numérotation :** le nom du fichier Classroom indique « Chapitre 06 », tandis que la page de couverture indique « Chapter 5 ». Le chapitre est classé ici après les réseaux de Petri (Chapitre-05) sans corriger le titre original.

[PDF des 102 diapositives capturées](diapositives-captures.pdf)

## Repères de lecture

Les notes sous les diapositives explicitent les symboles ou les corrections utiles. Les captures restent la référence pour les formules et dessins.

## Diapositive 1

UNIVERSITY OF SCIENCE AND TECHNOLOGY HOUARI BOUMEDIENE
FACULTY OF COMPUTER SCIENCE
Course
Méthodes formelles pour GL
ING 5 en Soft.Eng
Dr MEKAHLIA Fatma Zohra
Associate Professor
Laboratoire de Modélisation, Vérification et Evaluation des Performances des systèmes
complexes (MOVEP)
Bureau 123
1
,,
Chapter 5:
Logiques temporelles &
Technique de Model-Checking

![Diapositive 1 — capture du support](figures/page-001.png)

## Diapositive 2

LOGIQUE TEMPORELLE
Une logique temporelle est un formalisme
logique qui permet d'exprimer des propriétés
relatives à l'évolution d'un système au cours
de ses exécutions, en utilisant des opérateurs
permettant de raisonner sur le passé ou le futur
selon la logique considérée.
2
,,
Dr. F. MEKAHLIA

![Diapositive 2 — capture du support](figures/page-002.png)

## Diapositive 3

ÉVÉNEMENT : U1 ANNULE SA
RÉSERVATION
o Reprenons le système avec une seule place
disponible et deux utilisateurs U1 et U2.
Scénario initial:
➢ U1 ->Réservation confirmée ( La dernière
place lui est attribuée),
➢ (U2) ->En attente ( Il attend qu'une place se
libère).
3
Dr. F. MEKAHLIA

![Diapositive 3 — capture du support](figures/page-003.png)

## Diapositive 4

ÉVÉNEMENT : U1 ANNULE SA
RÉSERVATION
4
,,
Dr. F. MEKAHLIA
1.Annulation de U1: La transition
Annuler_Reservation est franchie.
2.Libération de la place: Le jeton représentant la
place attribuée à U1 est retiré et un jeton est remis
dans Places_Disponibles.
3.Réattribution à U2: Puisque U2 est en attente, la
transition Confirmer_U2 peut être franchie.

![Diapositive 4 — capture du support](figures/page-004.png)

## Diapositive 5

ÉVÉNEMENT : U1 ANNULE SA
RÉSERVATION
5
,,
Dr. F. MEKAHLIA
4.Nouvel état:
U1 : Annulée ; U2 : Confirmée ; aucune place ne reste
disponible.
Résultat:
La place libérée est attribuée à U2, sans double
réservation.
La question : Est-ce que ce réseau garantit
réellement que U2 sera servi après l'annulation de U1,
ou permet-il simplement que cette situation se
produise ?

![Diapositive 5 — capture du support](figures/page-005.png)

## Diapositive 6

ÉVÉNEMENT : U1 ANNULE SA
RÉSERVATION
o La propriété que nous souhaitons garantir est :
« Chaque fois que U1 annule sa réservation
alors que U2 est en attente, U2 doit
finalement obtenir la place. »
• Quel est l'événement déclencheur ?
L'annulation de U1 alors que U2 attend.
• Quel est le résultat attendu ? La confirmation
de U2.
• Quand doit-il se produire ? Dans le futur, après
l'annulation. 6
Dr. F. MEKAHLIA

![Diapositive 6 — capture du support](figures/page-006.png)

## Diapositive 7

FORMULE DE VÉRIFICATION
❑ La formule devient :
❑ Sachant que:
✓ G: on vérifie cette règle à tous les instants.
✓ AnnulationU1 et AttenteU2: U1 annule alors
que U2 attend.
✓ F(confirmationU2): U2 doit finalement être
confirmé,
✓ ->: si la situation se produit, la confirmation
doit suivre. 7
Dr. F. MEKAHLIA

![Diapositive 7 — capture du support](figures/page-007.png)

## Diapositive 8

FORMULE DE VÉRIFICATION
❑ C est vais que les réseaux de Petri nous permettent de
représenter le fonctionnement d'un système, d'identifier
ses états possibles et d'étudier les transitions qui
permettent de passer d'un état à un autre.
❑ Mais, est-ce que le fait qu'une transition soit activable
garantit qu'elle sera effectivement exécutée ?
❑ Autrement dit, pouvons-nous garantir que l'utilisateur
en attente obtiendra finalement la place, ou existe-t-il
un scénario dans lequel il restera indéfiniment en
attente ?
8
Dr. F. MEKAHLIA

![Diapositive 8 — capture du support](figures/page-008.png)

## Diapositive 9

FORMULE DE VÉRIFICATION
❑ Nous constatons donc que nous avons besoin
d'exprimer des propriétés qui ne concernent pas
uniquement un état du système, mais son
évolution au cours de ses différentes
exécutions.
❑ C'est précisément le rôle des logiques temporelles.
Elles nous permettent de formaliser des exigences
telles que : « un événement ne doit jamais se produire
» ou « lorsqu'un événement se produit, un autre
événement doit finalement suivre ».
❑ Nous allons étudier deux familles importantes de
logiques temporelles : LTL et CTL.
9
Dr. F. MEKAHLIA

![Diapositive 9 — capture du support](figures/page-009.png)

## Diapositive 10

NOTION DE TEMPS EN VÉRIFICATION FORMELLE
❑ Dans les logiques temporelles étudiées dans ce chapitre, le temps est
généralement représenté par une succession d'états.
❑ S1-> S2 -> S3: Les logiques temporelles permettent de raisonner
sur cette séquence et sur toutes les séquences possibles du système.
❑ Exemple: Annulation de U1 -> Libération de
la place -> Réattribution à U2 -> Nouvel
état ( U1 : Annulée ; U2 : Confirmée ; aucune
place ne reste disponible.)
10
Dr. F. MEKAHLIA

![Diapositive 10 — capture du support](figures/page-010.png)

## Diapositive 11

UNE AUTRE SITUATION INTÉRESSANTE
l'utilisateur prioritaire n'est pas servi !!
• U1 annule sa réservation.
• U2 est en attente.
• Une nouvelle demande U3 arrive.
• Le système accepte U3 avant U2 !!
➢ Même si le réseau respecte la contrainte « une seule
réservation par place », il peut violer la règle de
priorité selon laquelle le premier utilisateur en
attente doit être servi.
➢ Comment garantir que U2 sera servi avant U3
?
11
Dr. F. MEKAHLIA

![Diapositive 11 — capture du support](figures/page-011.png)

## Diapositive 12

UNE AUTRE SITUATION INTÉRESSANTE
Il faut d'abord modéliser cette politique de priorité
dans le réseau de Petri, par exemple avec les arcs
inhibiteurs et les conditions appropriées. Ensuite,
on peut exprimer une propriété temporelle
vérifiant son respect.
12
Cette propriété vérifie que la libération d'une place
alors que U2 attend est suivie de sa confirmation.
Pour garantir également qu'U3 ne passe pas devant
U2, il faut ajouter une propriété spécifique à la
priorité.
Dr. F. MEKAHLIA

![Diapositive 12 — capture du support](figures/page-012.png)

## Diapositive 13

CONTRAINTES À VÉRIFIER
Contrainte 01: Absence de double
réservation
Question : est-ce que deux utilisateurs peuvent
obtenir simultanément la même place ?
• Type : sûreté.
• Expression informelle : une place ne peut
jamais être attribuée à deux utilisateurs.
13
Cette propriété peut être étudiée à partir du
réseau de Petri. La logique temporelle permet de
l'exprimer formellement sur toutes les
exécutions.
Dr. F. MEKAHLIA

![Diapositive 13 — capture du support](figures/page-013.png)

## Diapositive 14

CONTRAINTES À VÉRIFIER
Contrainte 02: Réattribution après annulation
🞆 Question : si U1 annule sa réservation alors que U2
est en attente, U2 sera-t-il finalement servi ?
• Type : vivacité.
• Expression informelle : après l'annulation de U1,
la réservation de U2 doit finalement être confirmée.
Cette propriété est particulièrement intéressante : elle
permet de vérifier que le système ne laisse pas U2
attendre indéfiniment après la libération d'une place.
14
Dr. F. MEKAHLIA

![Diapositive 14 — capture du support](figures/page-014.png)

## Diapositive 15

CONTRAINTES À VÉRIFIER
Contrainte 03: Une place libérée ne doit pas être
perdue
🞆 Question : après une annulation, est-ce que la place
redevient disponible ou est-elle correctement
attribuée à un utilisateur en attente ?
🞆 On peut définir la propriété suivante :
🞆 après une annulation, la place doit finalement être
disponible ou attribuée à un utilisateur en attente.
🞆 Cette propriété permet notamment de détecter une
erreur de modélisation dans laquelle le jeton
représentant la place serait perdu lors de
l'annulation.
15
Dr. F. MEKAHLIA

![Diapositive 15 — capture du support](figures/page-015.png)

## Diapositive 16

CONTRAINTES À VÉRIFIER
• Contrainte 04: Toute demande doit
finalement être traitée,
• Question : un utilisateur peut-il rester
indéfiniment en attente ?
16
Cette propriété exprime une exigence globale de
vivacité.
Attention : elle n'est pas automatiquement
garantie par le réseau. Si le système autorise une
attente indéfinie, ou si une transition prioritaire
n'est jamais franchie, la propriété peut être
violée.
Dr. F. MEKAHLIA

![Diapositive 16 — capture du support](figures/page-016.png)

## Diapositive 17

DU RAISONNEMENT SUR LES RÉSEAUX DE
PETRI À LA LOGIQUE TEMPORELLE
• Les réseaux de Petri représentent les états et
les évolutions possibles d'un système.
• Les propriétés de sûreté permettent d'éviter les
comportements indésirables.
• Les propriétés de vivacité permettent d'étudier
la progression du système.
🞆 Question: Comment exprimer formellement
qu'une propriété doit être respectée à tous les
instants, ou qu'un événement doit
obligatoirement se produire dans le futur ? 17
Dr. F. MEKAHLIA

![Diapositive 17 — capture du support](figures/page-017.png)

## Diapositive 18

DU RAISONNEMENT SUR LES RÉSEAUX DE
PETRI À LA LOGIQUE TEMPORELLE
❑ Réponse: par les logiques temporelles qui
permettent de décrire les propriétés qui portent
sur l'évolution du système au cours de ses
exécutions, en utilisant des opérateurs
temporels.
18
Dr. F. MEKAHLIA

![Diapositive 18 — capture du support](figures/page-018.png)

## Diapositive 19

DU RAISONNEMENT SUR LES RÉSEAUX DE
PETRI À LA LOGIQUE TEMPORELLE
19
Réseaux de Petri
ordinaires Logiques temporelles
Représenter le système Spécifier formellement
son comportement
Identifier les états et les
transitions
Raisonner sur les
chemins d'exécution
Analyser les marquages
accessibles
Exprimer des propriétés
sur l'évolution
Étudier les blocages et
les conflits
Vérifier des obligations
portant sur le futur
Dr. F. MEKAHLIA

![Diapositive 19 — capture du support](figures/page-019.png)

## Diapositive 20

DU RAISONNEMENT SUR LES RÉSEAUX DE
PETRI À LA LOGIQUE TEMPORELLE
20
les réseaux de Petri permettent déjà d'analyser
formellement la sûreté, la vivacité, les blocages et
les comportements accessibles. La logique
temporelle ne remplace donc pas les réseaux de
Petri. Elle fournit un langage pour exprimer des
propriétés sur les exécutions du modèle, qui peuvent
ensuite être vérifiées par Model Checking.
Dr. F. MEKAHLIA

![Diapositive 20 — capture du support](figures/page-020.png)

## Diapositive 21

LOGIQUE TEMPORELLE LTL ET CTL
➢ LTL et CTL classiques permettent d'exprimer des
propriétés temporelles qualitatives:
• U2 doit finalement être confirmé après l'annulation de
U1.
• Une demande ne doit jamais rester sans traitement sur
une exécution.
• Une place ne doit jamais être attribuée deux fois.
➢ Mais pas directement des délais précis comme:
• une demande doit être traitée en moins de 5 minutes.
• U2 doit être confirmé dans les 5 secondes qui suivent
l'annulation de U1.
➢ Pour cela, il faut utiliser une logique temporelle
métrique ou un modèle temporisé, par exemple un
réseau de Petri temporisé.
21
Dr. F. MEKAHLIA

![Diapositive 21 — capture du support](figures/page-021.png)

## Diapositive 22

PRÉSENTATION DE LA LOGIQUE LTL
❑ La logique temporelle linéaire (Linear Temporal Logic ;LTL) est une
logique formelle qui permet de décrire les propriétés temporelles d'un
système en considérant ses exécutions comme des séquences linéaires
d'états.
❑ Autrement dit, LTL permet de raisonner sur une seule exécution du
système à la fois.
❑ Une exécution est représentée par une séquence infinie :
22
Dr. F. MEKAHLIA

![Diapositive 22 — capture du support](figures/page-022.png)

## Diapositive 23

PRÉSENTATION DE LA LOGIQUE LTL
➢ LTL permet d'exprimer des propriétés concernant :
• Ce qui est vrai actuellement.
• Ce qui sera vrai à l'étape suivante.
• Ce qui sera vrai à un moment dans le futur.
• Ce qui restera toujours vrai.
• Ce qui doit rester vrai jusqu'à ce qu'un événement se
produise.
➢ Une formule LTL est interprétée sur une exécution.
➢ Dans le cadre de la vérification d'un système, on
cherche généralement à savoir si toutes les
exécutions possibles satisfont la formule considérée.
23
Dr. F. MEKAHLIA

![Diapositive 23 — capture du support](figures/page-023.png)

## Diapositive 24

LES OPÉRATEURS TEMPORELS
IL existe quatre opérateurs temporels
fondamentaux:
24
Symbole Signification
G Toujours : Globally
F Éventuellement dans le futur: Eventually
X À l'état suivant: Next
U Jusqu’à: Until
Dr. F. MEKAHLIA

![Diapositive 24 — capture du support](figures/page-024.png)

## Diapositive 25

SYNTAXE DE LTL
➢ Les formules LTL sont construites à partir de
propositions atomiques, de connecteurs logiques
et d'opérateurs temporels.
A. Propositions atomiques
➢ Une proposition atomique représente une
propriété élémentaire du système.
Exemples :
• p : un processus est actif.
• q : une opération est terminée.
• r : une ressource est disponible.
25
Dr. F. MEKAHLIA

![Diapositive 25 — capture du support](figures/page-025.png)

## Diapositive 26

SYNTAXE DE LTL
➢ Les propositions atomiques peuvent être
combinées avec les connecteurs logiques
classiques :
26
Dr. F. MEKAHLIA
Connecteur Signification
¬p Non p
p ∧ q p ET q
p ∨ q p OU q
p → q p implique q

![Diapositive 26 — capture du support](figures/page-026.png)

## Diapositive 27

SYNTAXE DE LTL
B. Opérateurs temporels
LTL utilise principalement quatre opérateurs temporels.
❑ Next ;Suivant: La propriété sera vraie à l'étape suivante
(Xp) càd Au prochain état, p sera vraie.
❑ Éventuellement: La propriété sera vraie à un moment
dans le futur (Fp) càd p sera vraie au moins une fois
dans le futur.
❑ Globally ;Toujours: La propriété restera vraie à tous les
instants (Gp) càd p est vraie à chaque instant de
l'exécution.
❑ Until (Up) ; Jusqu’à: Une propriété reste vraie jusqu'à ce
qu'une autre devienne vraie (p U q) càd p reste vraie
jusqu'à ce que q devienne vraie, et q doit finir par se
produire.
27
Dr. F. MEKAHLIA

![Diapositive 27 — capture du support](figures/page-027.png)

## Diapositive 28

SÉMANTIQUE DE LTL
❑ La sémantique définit les conditions dans lesquelles
une formule LTL est vraie ou fausse sur une
exécution.
❑ Soit une exécution :
σ = s0, s1, s2, ...
❑ On note : σ, i ⊨ p
❑ Pour indiquer que la proposition (p) est vraie à la
position (i) de l'exécution.
❑ Les principales règles sémantiques sont : 28
Dr. F. MEKAHLIA

![Diapositive 28 — capture du support](figures/page-028.png)

## Diapositive 29

SÉMANTIQUE DE LTL
🞆 Il faut remarquer que les propriétés temporelles sont
évaluées à partir de la position considérée, et non
uniquement à partir de l'état initial.
29
Dr. F. MEKAHLIA
Formule Signification
σ, i ⊨ Xp p est vraie à la position suivante.
σ, i ⊨ Fp p est vraie à une position future ou
actuelle.
σ, i ⊨ Gp p est vraie à toutes les positions futures ou
actuelles.
σ, i ⊨pUq p devient vraie et p reste vraie jusqu'à
cette position.

![Diapositive 29 — capture du support](figures/page-029.png)

## Diapositive 30

PROPRIÉTÉS EXPRIMABLES EN LTL
❑ Les logiques temporelles permettent notamment
d'exprimer plusieurs catégories de propriétés.
A. Propriétés de sûreté (Safety)
❑ Une propriété de sûreté exprime qu'un événement
indésirable ne doit jamais se produire.
❑ Exemple :
G¬p
❑ Cela signifie que la proposition (p) ne doit jamais être
vraie.
30
Dr. F. MEKAHLIA

![Diapositive 30 — capture du support](figures/page-030.png)

## Diapositive 31

PROPRIÉTÉS EXPRIMABLES EN LTL
❑ Les logiques temporelles permettent notamment
d'exprimer plusieurs catégories de propriétés.
B. Propriétés de vivacité (Liveness)
❑ Une propriété de vivacité exprime qu'un événement
attendu doit finir par se produire. Fp
❑ Cela signifie que (p) doit devenir vraie à un moment
dans le futur.
31
Dr. F. MEKAHLIA

![Diapositive 31 — capture du support](figures/page-031.png)

## Diapositive 32

PROPRIÉTÉS EXPRIMABLES EN LTL
C. Propriétés d'équité (Fairness)
❑ Les propriétés d'équité permettent de raisonner sur la
récurrence de certains événements.
Par exemple : GFp
❑ Cela signifie que (p) se produit infiniment souvent.
De même : FGp
❑ signifie qu'à partir d'un certain instant, (p) reste
toujours vraie.
32
Dr. F. MEKAHLIA

![Diapositive 32 — capture du support](figures/page-032.png)

## Diapositive 33

MODEL-CHECKING EN LTL
❑ Le Model-Checking en LTL consiste à vérifier si une
formule temporelle est satisfaite par les exécutions
d'un système de transition donné.
❑ On distingue notamment :
1 Le Model-Checking existentiel : existe-t-il une
exécution qui satisfait la formule ?
2 Le Model-Checking universel : toutes les
exécutions satisfont-elles la formule ?
3 Le Model-Checking d'un chemin : une exécution
donnée satisfait-elle la formule ?
❑ Un point important est que, même si le système de
transition est fini, il peut générer un nombre infini
d'exécutions.
33
Dr. F. MEKAHLIA

![Diapositive 33 — capture du support](figures/page-033.png)

## Diapositive 34

MODEL-CHECKING EN LTL
❑ la propriété des modèles ultimement périodiques
(ultimately periodic models). Une exécution de ce type
comporte :
1 Un préfixe fini.
2 Une boucle qui se répète indéfiniment.
❑ Cette propriété joue un rôle essentiel dans les
procédures de décision et les algorithmes de
vérification de LTL.
34
Dr. F. MEKAHLIA

![Diapositive 34 — capture du support](figures/page-034.png)

## Diapositive 35

SYNTHÈSE DE LTL
35
Élément LTL
Type de temps Linéaire
Unité d'interprétation Une exécution
Opérateurs principaux X, F, G, U
Objectif Décrire l'évolution
temporelle d'une exécution
Propriétés Sûreté, vivacité, équité
Modèle Séquence infinie d'états
Dr. F. MEKAHLIA

![Diapositive 35 — capture du support](figures/page-035.png)

## Diapositive 36

Logique temporelle à temps arborescent
(CTL: Computation Tree Logic)
36
Dr. F. MEKAHLIA

![Diapositive 36 — capture du support](figures/page-036.png)

## Diapositive 37

PRINCIPE DU CTL
❑ CTL signifie Computation Tree Logic, ou
logique temporelle à temps arborescent, repose
sur une représentation différente du temps.
❑ Contrairement à LTL, qui considère une seule
exécution à la fois, les logiques à temps
arborescent prennent en considération les
différents chemins possibles à partir d'un état
donné.
❑ En effet, dans un système non déterministe, un
état peut avoir plusieurs états successeurs.
❑ Cela signifie qu'à partir d'un même état,
plusieurs évolutions peuvent être possibles.
37
Dr. F. MEKAHLIA

![Diapositive 37 — capture du support](figures/page-037.png)

## Diapositive 38

Arbre des chemins d'exécution possibles
d'un système (Principe de la logique LTL/
CTL)
38
Dr. F. MEKAHLIA

![Diapositive 38 — capture du support](figures/page-038.png)

## Diapositive 39

PRINCIPE DU CTL
o Un système informatique peut avoir plusieurs
choix d'exécution à partir d'un même état.
o Prenons un état initial S0 à partir duquel deux
comportements sont possibles :
• Le système peut atteindre l'état S1.
• Le système peut atteindre l'état S2.
o À partir de S1, il peut atteindre S3 ou S4. À
partir de S2, il peut atteindre S5.
o On obtient alors un arbre de comportements :
✓ s0 → s1 → s3
✓ s0 → s1 → s4
✓ s0 → s2 → s5
39
Dr. F. MEKAHLIA

![Diapositive 39 — capture du support](figures/page-039.png)

## Diapositive 40

PRINCIPE DU CTL
o L'idée fondamentale de CTL est de pouvoir
exprimer deux types de propriétés :
• Propriétés existentielles : il existe au moins
un chemin d'exécution qui satisfait une
propriété.
• Propriétés universelles : tous les chemins
d'exécution satisfont une propriété.
o Cette distinction est essentielle pour la
vérification des systèmes concurrents et
répartis, car plusieurs comportements peuvent
être possibles à partir d'un même état.
40
Dr. F. MEKAHLIA

![Diapositive 40 — capture du support](figures/page-040.png)

## Diapositive 41

POURQUOI ÉTUDIER PLUSIEURS CHEMINS
D'EXÉCUTION ?
o L'objectif du CTL est de savoir s'il existe au
moins un chemin ou si tous les chemins
satisfont une propriété est de distinguer ce que
le système peut faire de ce que le système
garantit de faire.
o Autrement dit, il ne suffit pas de savoir que le
système fonctionne dans un scénario favorable.
Il faut aussi vérifier s'il fonctionne correctement
dans tous les scénarios possibles.
41
Dr. F. MEKAHLIA

![Diapositive 41 — capture du support](figures/page-041.png)

## Diapositive 42

POURQUOI ÉTUDIER PLUSIEURS CHEMINS
D'EXÉCUTION ?
o Dans un système informatique, plusieurs comportements
peuvent être possibles à partir d'un même état. Notre
objectif n'est pas seulement de vérifier si le système peut
fonctionner correctement dans un scénario donné, mais
aussi de vérifier s'il garantit un fonctionnement correct
dans tous les scénarios possibles.
o C'est pour cela que CTL introduit deux quantificateurs :
le quantificateur existentiel , qui permet de vérifier
l'existence d'au moins un chemin satisfaisant une
propriété, et le quantificateur universel, qui permet
de vérifier si cette propriété est satisfaite sur tous les
chemins.
• ∃ permet de vérifier ce que le système est capable de faire.
• ∀ permet de vérifier ce que le système est obligé de faire,
selon le modèle. 42
Dr. F. MEKAHLIA

![Diapositive 42 — capture du support](figures/page-042.png)

## Diapositive 43

EXEMPLE
o Prenons notre système de réservation avec une
seule place disponible :
• U1 réserve la dernière place.
• U2 en attente.
• U1 annule sa réservation.
• Le système doit attribuer la place libérée à U2.
o À partir de l'état où U1 annule, plusieurs
comportements peuvent être possibles dans le
modèle :
✓ État initial : U1 annule, U2 attend.
➢ Chemin 1: S0 → S1 : (U2 est confirmé.)
➢ Chemin 2: S0 → S2 → ... : (U2 reste
indéfiniment en attente.) !!!!!! 43
Dr. F. MEKAHLIA

![Diapositive 43 — capture du support](figures/page-043.png)

## Diapositive 44

SYNTAXE DE CTL : LES DEUX CATÉGORIES
D'OPÉRATEURS
o CTL utilise deux catégories d'opérateurs :
1- Les quantificateurs de chemins : ∀ et ∃.
2- Les opérateurs temporels : X, F, G et U.
o Une formule CTL associe obligatoirement un
quantificateur de chemin à un opérateur
temporel.
44
Dr. F. MEKAHLIA

![Diapositive 44 — capture du support](figures/page-044.png)

## Diapositive 45

QUANTIFICATION SUR LES CHEMINS
o La principale caractéristique des logiques à
temps arborescent est l'utilisation de
quantificateurs sur les chemins d'exécution.
o Deux quantificateurs sont fondamentaux:
✓ Le quantificateur universel: All paths
(Tous les chemins): ∀
La propriété doit être vraie sur tous les chemins
possibles à partir de l'état considéré.
✓ Le quantificateur existentiel: Exists a path
(Il existe un chemin): ∃
La propriété doit être vraie sur au moins un
chemin possible à partir de l'état considéré. 45
Dr. F. MEKAHLIA

![Diapositive 45 — capture du support](figures/page-045.png)

## Diapositive 46

QUANTIFICATION SUR LES CHEMINS
Exemple :
o Considérons un état initial s0 qui possède deux
successeurs s1et s2.
✓ ∀ permet de considérer les deux chemins
possibles (Tous les chemins satisfont la
propriété).
✓ ∃ permet d'exprimer qu'au moins un de ces
chemins satisfait une propriété (Au moins un
chemin satisfait la propriété).
o Cette distinction est fondamentale pour
comprendre CTL.
46
Dr. F. MEKAHLIA

![Diapositive 46 — capture du support](figures/page-046.png)

## Diapositive 47

QUANTIFICATION SUR LES CHEMINS
o Les quantificateurs ∀ et ∃ ne sont pas des
opérateurs temporels. Ils quantifient sur les
chemins.
o Les opérateurs X, F, G et U précisent ensuite
quand ou comment la propriété doit être
satisfaite. Par exemple :
47
∃ F p : il existe un chemin où p sera vraie
éventuellement.
∀ Fp sur tous les chemins, p sera vraie
éventuellement.
∃ Gp il existe un chemin où p reste toujours vraie.
∀Gp sur tous les chemins, p reste toujours vraie.
Dr. F. MEKAHLIA

![Diapositive 47 — capture du support](figures/page-047.png)

## Diapositive 48

LES OPÉRATEURS TEMPORELS EN CTL
X : Next (prochain état)
1- ∃X φ: il existe un chemin dont le prochain état
satisfait φ.
2- ∀X φ : sur tous les chemins, le prochain état
satisfait φ.
Exemple :
φ = ¬double_reservation
✓ ∀X φ
✓ Interprétation : depuis l'état courant, tous les
états accessibles en une transition respectent
l'absence de double réservation. 48
Dr. F. MEKAHLIA

![Diapositive 48 — capture du support](figures/page-048.png)

## Diapositive 49

LES OPÉRATEURS TEMPORELS EN CTL
F : Finally (éventuellement, dans le futur)
1- ∃F φ: il existe un chemin sur lequel φ sera
vraie à un moment futur,
2- ∀F φ : sur tous les chemins, φ sera vraie à un
moment futur.
Exemple :
φ = confirmation_U2
✓ ∃F φ
✓ Interprétation : il existe au moins un
comportement du système dans lequel U2 finit
par obtenir une place. 49
Dr. F. MEKAHLIA

![Diapositive 49 — capture du support](figures/page-049.png)

## Diapositive 50

LES OPÉRATEURS TEMPORELS EN CTL
G : Globally (toujours)
1- ∃G φ : il existe un chemin sur lequel φ reste
toujours vraie.
2- ∀G φ : sur tous les chemins, φ reste toujours vraie.
Exemple :
φ = ¬double_reservation
✓ ∀G φ
✓ Interprétation : dans tous les états accessibles et sur
tous les comportements possibles du système, il
n'existe jamais de double réservation.
50
Dr. F. MEKAHLIA

![Diapositive 50 — capture du support](figures/page-050.png)

## Diapositive 51

LES OPÉRATEURS TEMPORELS EN CTL
U : Until (jusqu'à ce que)
L'opérateur U permet d'exprimer qu'une propriété doit rester
vraie jusqu'à ce qu'une autre propriété devienne vraie.
1- ∃ [φ U μ]: il existe un chemin sur lequel φ reste vraie jusqu'à
ce que ψ devienne vraie.
2- ∀ [φ U μ] : sur tous les chemins, φ reste vraie jusqu'à ce que μ
devienne vraie.
Exemple :
φ = attente_U2
μ = confirmation_U2
✓ ∀ φ U μ ,
✓ Interprétation : sur tous les chemins, U2 reste en attente
jusqu'à ce que sa réservation soit confirmée.
Attention : dans la sémantique classique de Until, μ doit finir
par devenir vraie. Il ne suffit pas que φ reste vraie
indéfiniment.
51
Dr. F. MEKAHLIA

![Diapositive 51 — capture du support](figures/page-051.png)

## Diapositive 52

DIFFÉRENCE ENTRE LTL ET CTL
52
LTL CTL
Logique temporelle linéaire Logique temporelle
arborescente
Raisonne sur des exécutions
(chemins)
Raisonne sur les chemins
possibles à partir d'un état
Utilise G, F, X, U Utilise ∀ et ∃ associés à X, F, G,
U
Exprime une propriété sur une
exécution
Permet de distinguer les
propriétés vraies sur tous les
chemins ou sur au moins un
chemin
Dr. F. MEKAHLIA

![Diapositive 52 — capture du support](figures/page-052.png)

## Diapositive 53

DIFFÉRENCE ENTRE LTL ET CTL
o Exemple :
• LTL : « Une demande est éventuellement
confirmée. »
• CTL : « Il existe un chemin où la demande est
éventuellement confirmée » ou « Sur tous les
chemins, la demande est éventuellement
confirmée ».
Attention: Ces deux dernières propriétés ne sont
pas équivalentes !!
53
Dr. F. MEKAHLIA

![Diapositive 53 — capture du support](figures/page-053.png)

## Diapositive 54

Structure de Kripke
54

![Diapositive 54 — capture du support](figures/page-054.png)

## Diapositive 55

STRUCTURE DE KRIPKE
o Pour vérifier une propriété LTL ou CTL, le système
doit être représenté sous forme d'une structure de
Kripke.
o Une structure de Kripke est un graphe orienté
sous forme de modèle mathématique qui représente
les états possibles d'un système et les transitions
entre ces états.
o Elle est définie par : K=(S, s0,R, AP, L,)
Où :
• S : ensemble des états.
• s0 : ensemble des états initiaux.
• R : relation de transition entre les états,
• AP : ensemble des propositions atomiques ;
• L : fonction d'étiquetage associant les propositions
vraies à chaque état. 55
Dr. F. MEKAHLIA

![Diapositive 55 — capture du support](figures/page-055.png)

## Diapositive 56

STRUCTURE DE KRIPKE
❑ le système de transitions et la structure de
Kripke sont deux représentations proches. La
structure de Kripke met explicitement en
évidence les propositions atomiques vraies dans
chaque état, ce qui permet d'interpréter les
formules temporelles.
56
Dr. F. MEKAHLIA

![Diapositive 56 — capture du support](figures/page-056.png)

## Diapositive 57

COMMENT LTL UTILISE-T-ELLE LA
STRUCTURE DE KRIPKE ?
o LTL utilise la structure de Kripke pour générer les
chemins d'exécution possibles du système.
Cependant, elle raisonne sur un chemin à la fois,
considéré comme une séquence linéaire d'états :
σ = s0, s1, s2, ...
o Chaque chemin représente une exécution possible
du système.
o Les opérateurs temporels LTL sont interprétés le
long de cette séquence :
• X p : p est vraie dans l'état suivant.
• F p : p deviendra vraie à un moment futur.
• G p : p reste toujours vraie.
• pUq : p reste vraie jusqu'à ce que q devienne vraie. 57
Dr. F. MEKAHLIA

![Diapositive 57 — capture du support](figures/page-057.png)

## Diapositive 58

COMMENT CTL UTILISE-T-ELLE LA
STRUCTURE DE KRIPKE ?
o CTL (Computation Tree Logic) utilise également
la structure de Kripke.
o Mais contrairement à LTL, CTL introduit
explicitement des quantificateurs de
chemins dans sa syntaxe :
• ∀ : sur tous les chemins possibles (All paths).
• ∃: il existe au moins un chemin possible (Exists
a path).
o Ces quantificateurs sont associés aux
opérateurs temporels : ∀X; ∀F, ∃X, ∃F, .....
58
Dr. F. MEKAHLIA

![Diapositive 58 — capture du support](figures/page-058.png)

## Diapositive 59

o LTL et CTL utilisent toutes les deux les
structures de Kripke pour modéliser les
systèmes à états et transitions.
o La différence réside dans leur manière de
raisonner sur les chemins d'exécution :
• LTL : analyse les propriétés temporelles le long
des chemins d'exécution, avec une vérification
standard sur tous les chemins.
• CTL : permet de quantifier explicitement sur
les chemins possibles, en distinguant les
propriétés qui doivent être vraies sur tous les
chemins de celles qui sont vraies sur au moins
un chemin.
59
Dr. F. MEKAHLIA

![Diapositive 59 — capture du support](figures/page-059.png)

## Diapositive 60

ILLUSTRATION AVEC LE SYSTÈME DE
RÉSERVATION
Considérons une structure de Kripke
représentant notre système de réservation, où:
S0 : U1 vient d'annuler sa réservation.
S3 : U2 est confirmé.
S4 : U2 reste en attente.
S5 : le système suit une
autre évolution.
60
Dr. F. MEKAHLIA

![Diapositive 60 — capture du support](figures/page-060.png)

## Diapositive 61

LTL
Avec LTL, On veut exprimer :
F(Confirmationu2)
o Cela signifie que, sur un chemin d'exécution
donné, U2 finit par être confirmé.
o Dans le cadre du Model Checking LTL
standard, on vérifie que cette formule est vraie
sur tous les chemins issus de l'état initial.
o Si un chemin conduit à S4 et permet à U2 de
rester indéfiniment en attente, la propriété est
fausse.
61
Dr. F. MEKAHLIA

![Diapositive 61 — capture du support](figures/page-061.png)

## Diapositive 62

CTL
o Avec CTL On peut exprimer deux propriétés
différentes :
✓ ∃F(Confirmationu2)
➢ Il existe au moins un chemin permettant à U2
d'obtenir la place.
✓ ∀F(Confirmationu2)
➢ Sur tous les chemins possibles, U2 finit par
obtenir la place.
o La distinction entre possibilité et garantie est
directement exprimée par les quantificateurs
∃ et ∀. 62
Dr. F. MEKAHLIA

![Diapositive 62 — capture du support](figures/page-062.png)

## Diapositive 63

SÉMANTIQUE DE CTL
o Contrairement à LTL, CTL distingue deux
catégories de formules :
• Les formules d'état (State Formulae), évaluées sur
les états du système.
• Les formules de chemin (Path Formulae),
évaluées sur les chemins d'exécution.
o Cette distinction est importante dans la construction
de la syntaxe et de la sémantique des logiques à
temps arborescent.
o Dans CTL, les formules d'état sont construites à
partir des propositions atomiques, des connecteurs
logiques et des combinaisons des quantificateurs de
chemin avec les opérateurs temporels. 63
Dr. F. MEKAHLIA

![Diapositive 63 — capture du support](figures/page-063.png)

## Diapositive 64

SÉMANTIQUE DE CTL
Par exemple :
- ∀G φ
- est une formule d'état qui signifie que φ est
vraie dans tous les états accessibles depuis
l'état courant.
De même : ∃F φ
signifie qu'il existe un chemin qui permet
d'atteindre un état où φ est vraie.
64
Dr. F. MEKAHLIA

![Diapositive 64 — capture du support](figures/page-064.png)

## Diapositive 65

Algorithmes de Model-Checking
65

![Diapositive 65 — capture du support](figures/page-065.png)

## Diapositive 66

DÉFINITION DU MODEL-CHECKING
o Le Model-Checking est une technique de
vérification formelle qui permet de vérifier
automatiquement si un système de transition
satisfait une propriété exprimée dans une
logique formelle.
o Il repose sur trois éléments :
1. Un modèle représentant le système étudié.
2. Une formule logique exprimant une propriété à
vérifier.
3. Un algorithme permettant de déterminer si le
modèle satisfait cette propriété.
66
Dr. F. MEKAHLIA

![Diapositive 66 — capture du support](figures/page-066.png)

## Diapositive 67

DÉFINITION DU MODEL-CHECKING
Le problème général peut être représenté par :
M ⊨ φ
Où :
• M représente le modèle du système.
• φ représente la propriété formelle.
• ⊨ signifie « satisfait ».
▪ La question consiste donc à déterminer si la
propriété φ est vraie dans le modèle M.
67
Dr. F. MEKAHLIA

![Diapositive 67 — capture du support](figures/page-067.png)

## Diapositive 68

PRINCIPE GÉNÉRAL DU MODEL-CHECKING
Le processus de vérification suit généralement les
étapes suivantes :
68
1. Modélisation du système
Construction du système de transition
2. Spécification des propriétés
Formulation des propriétés en LTL ou CTL
3. Exécution de l'algorithme
Vérification automatique du modèle
4. Résultat de la vérification
Propriété satisfaite ou non satisfaite
5. Analyse du résultat
Étude d'un éventuel contre-exemple
1. Modélisation du système
Construction du système de transition
2. Spécification des propriétés
Formulation des propriétés en LTL ou CTL
3. Exécution de l'algorithme
Vérification automatique du modèle
4. Résultat de la vérification
Propriété satisfaite ou non satisfaite

![Diapositive 68 — capture du support](figures/page-068.png)

## Diapositive 69

LES DIFFÉRENTS PROBLÈMES DE
DÉCISION
o Ils existent plusieurs problèmes logiques.
A. Problème de satisfiabilité (Satisfiability)
Il consiste à déterminer s'il existe un modèle dans
lequel une formule donnée est vraie.
SAT φ
Question : existe-t-il au moins un modèle
satisfaisant φ ?
69
Dr. F. MEKAHLIA

![Diapositive 69 — capture du support](figures/page-069.png)

## Diapositive 70

LES DIFFÉRENTS PROBLÈMES DE
DÉCISION
B. Problème de validité (Validity) Il consiste à
déterminer si une formule est vraie dans tous les
modèles considérés.
⊨ φ
Question : la formule φ est-elle toujours vraie ?
70
Dr. F. MEKAHLIA

![Diapositive 70 — capture du support](figures/page-070.png)

## Diapositive 71

LES DIFFÉRENTS PROBLÈMES DE
DÉCISION
C. Problème de Model-Checking
Il consiste à vérifier si une formule est satisfaite
par un modèle donné.
M ⊨ φ
Question : le modèle considéré satisfait-il la
propriété φ ?
Ces trois problèmes sont liés, mais ils ne
répondent pas à la même question.
71
Dr. F. MEKAHLIA

![Diapositive 71 — capture du support](figures/page-071.png)

## Diapositive 72

Algorithmes de Model-Checking pour LTL
72

![Diapositive 72 — capture du support](figures/page-072.png)

## Diapositive 73

ALGORITHMES DE MODEL-CHECKING
POUR LTL
Il existe plusieurs procédures de décision pour
LTL:
• La propriété des modèles ultimement
périodiques.
• Les procédures de décision fondées sur cette
propriété.
• Le Model-Checking existentiel et universel.
• La vérification d'un chemin ultimement
périodique.
73
Dr. F. MEKAHLIA

![Diapositive 73 — capture du support](figures/page-073.png)

## Diapositive 74

ALGORITHMES DE MODEL-CHECKING
POUR LTL
A- Propriété des modèles ultimement
périodiques: Une propriété importante de LTL est
que toute formule satisfiable possède un modèle
ultimement périodique.
o Un tel modèle possède deux parties :
• Un préfixe fini.
• Une partie périodique qui se répète indéfiniment.
74
Dr. F. MEKAHLIA

![Diapositive 74 — capture du support](figures/page-074.png)

## Diapositive 75

ALGORITHMES DE MODEL-CHECKING
POUR LTL
B- Vérification d'un chemin
o Lorsqu'un chemin est représenté sous forme
ultimement périodique, il est possible de vérifier
une formule LTL en évaluant progressivement
ses sous-formules sur les positions du chemin.
o Il existe un algorithme d'étiquetage qui marque
les positions du modèle par les sous-formules
qu'elles satisfont.
o L'évaluation s'effectue à partir des sous-formules
les plus simples, puis progresse vers les formules
plus complexes.
75
Dr. F. MEKAHLIA

![Diapositive 75 — capture du support](figures/page-075.png)

## Diapositive 76

ALGORITHMES DE MODEL-CHECKING
POUR LTL
C- Complexité
- Le problème de Model-Checking de LTL, dans sa
formulation générale sur les systèmes finis, est
dans la classe PSPACE et est PSPACE-complet.
-Cela signifie que la difficulté du problème dépend
notamment de la taille de la formule et du modèle
considéré.
• Même si le système informatique possède un
nombre fini d'états, vérifier
automatiquement une propriété LTL peut
nécessiter beaucoup de ressources de calcul
(Le temps d'exécution et La mémoire nécessaire
au calcul) , notamment lorsque le modèle ou
la formule deviennent grands.
76
Dr. F. MEKAHLIA

![Diapositive 76 — capture du support](figures/page-076.png)

## Diapositive 77

ALGORITHMES DE MODEL-CHECKING POUR
LTL
Q: Si nous avons deux systèmes de réservation qui
respectent exactement la même propriété LTL, mais que
le deuxième possède beaucoup plus d'états et de
transitions, est-ce que la vérification nécessitera
nécessairement les mêmes ressources de calcul ?
R: non. Le deuxième modèle peut nécessiter davantage
de temps et de mémoire, car son espace d'états est plus
important. La complexité théorique nous renseigne sur
le comportement possible de l'algorithme lorsque la
taille des entrées augmente.
Conclusion: le Model Checking LTL est PSPACE- complet. la vérification automatique de propriétés
temporelles possède une difficulté théorique
importante dans le cas général, même si les outils
de Model Checking peuvent être très efficaces sur
des modèles pratiques de taille raisonnable. 77
Dr. F. MEKAHLIA

![Diapositive 77 — capture du support](figures/page-077.png)

## Diapositive 78

ALGORITHMES DE MODEL-CHECKING
POUR LTL
si la vérification LTL peut devenir coûteuse,
comment peut-on rendre le Model Checking
réalisable sur des systèmes réels ?
✓ Il ne faut pas abandonner LTL. Il faut plutôt
adopter des stratégies pour maîtriser la taille
du modèle et la complexité de la vérification.
1. Réduire la taille du modèle (State Space
Reduction)
2. Utiliser des techniques de réduction de l'espace
d'états
3. Simplifier les propriétés LTL
4. Utiliser des outils adaptés 78
Dr. F. MEKAHLIA

![Diapositive 78 — capture du support](figures/page-078.png)

## Diapositive 79

ALGORITHMES DE MODEL-CHECKING POUR
LTL
o La complexité PSPACE-complete ne signifie pas que
le Model Checking est inutilisable. Elle signifie que
le problème peut devenir difficile dans le pire des
cas.
o En pratique, les chercheurs utilisent :
• Des modèles abstraits et maîtrisés.
• Des techniques de réduction de l'espace d'états.
• Des formules adaptées aux propriétés à vérifier.
• Des outils de vérification optimisés.
La complexité théorique nous indique les limites
potentielles de la vérification automatique. Les
techniques d'optimisation et de réduction
permettent de rendre cette vérification
applicable à des systèmes réels.
79
Dr. F. MEKAHLIA

![Diapositive 79 — capture du support](figures/page-079.png)

## Diapositive 80

Le problème de complexité existe également
pour le Model Checking en CTL ?
80

![Diapositive 80 — capture du support](figures/page-080.png)

## Diapositive 81

ALGORITHMES DE MODEL-CHECKING
POUR CTL
o Oui. Le problème de complexité existe
également pour le Model Checking en CTL,
mais il n'a pas exactement la même complexité
que pour LTL.
o La différence est: Pour les systèmes à états
finis, on distingue deux situations :
81
Logique Complexité du Model Checking
LTL PSPACE-complet (complexité combinée)
CTL P-complet (complexité combinée)
Dr. F. MEKAHLIA

![Diapositive 81 — capture du support](figures/page-081.png)

## Diapositive 82

POURQUOI CTL EST-ELLE MOINS
COÛTEUSE À VÉRIFIER ?
o La différence vient principalement de la manière
dont les deux logiques représentent les propriétés
temporelles.
En LTL :
o On exprime les propriétés le long des chemins
d'exécution. Pour vérifier une formule, une approche
classique consiste à construire un automate de
Büchi correspondant à sa négation, puis à le
combiner avec le système.
o Cette construction peut produire un automate dont
la taille est exponentielle par rapport à la taille de la
formule.
En CTL :
o Les propriétés combinent explicitement les
quantificateurs de chemins A et E avec les
opérateurs temporels X, F, G et U.
82
Dr. F. MEKAHLIA

![Diapositive 82 — capture du support](figures/page-082.png)

## Diapositive 83

EST-CE QUE CTL ÉVITE DONC LES
PROBLÈMES DE PERFORMANCE ?
o Pas totalement !
o Même si le problème de Model Checking CTL est
polynomial, la taille du système peut devenir très
importante.
o Par exemple, dans notre système de réservation :
1- Avec deux utilisateurs et une seule place, le nombre
d'états accessibles reste limité.
2- Avec des milliers d'utilisateurs, plusieurs places, des
annulations et des demandes simultanées, le nombre
d'états accessibles peut augmenter considérablement.
o C'est le problème bien connu de l'explosion de l'espace
d'états (State Space Explosion).
o Il faut donc toujours envisager des techniques de
réduction du modèle, comme la réduction par symétrie
et la réduction par ordre partiel.
83
Dr. F. MEKAHLIA

![Diapositive 83 — capture du support](figures/page-083.png)

## Diapositive 84

ALGORITHME DE MODEL-CHECKING
POUR CTL
o L’algorithme fondamental est: l'algorithme
d'étiquetage (Labelling Algorithm).
o Cet algorithme permet de vérifier une
formule CTL sur un système de transition fini.
84
Dr. F. MEKAHLIA

![Diapositive 84 — capture du support](figures/page-084.png)

## Diapositive 85

PRINCIPE DE L'ALGORITHME
🞆 L'idée principale consiste à déterminer, pour
chaque sous-formule d'une formule CTL,
l'ensemble des états du système qui satisfont
cette sous-formule.
🞆 On commence par les propositions atomiques,
puis on construit progressivement les ensembles
correspondant aux formules plus complexes.
🞆 Soit : T = (S,R,L) ; et une formule CTL φ.
🞆 On cherche à calculer : [φ]T
🞆 Qui représente l'ensemble des états du
système T qui satisfont la formule φ, où:
85
Dr. F. MEKAHLIA

![Diapositive 85 — capture du support](figures/page-085.png)

## Diapositive 86

PRINCIPE DE L'ALGORITHME
• T : le système étudié (par exemple, un système
de transitions ou une structure de Kripke).
• φ : une formule logique que l'on souhaite
vérifier.
• [ ]: une notation qui désigne la sémantique,
c'est-à-dire l'interprétation d'une expression.
• [φ]T : l'ensemble des états du système T dans
lesquels la formule φ est vraie.
86
Dr. F. MEKAHLIA

![Diapositive 86 — capture du support](figures/page-086.png)

## Diapositive 87

PRINCIPE DE L'ALGORITHME
• Exemple: notre système possède quatre états :
• Considérons la formule : φ = ConfirmationU2
• Elle signifie : « U2 possède une réservation
confirmée ». Supposons que cette proposition
soit vraie uniquement dans l'état s3.
o On écrit alors : [ConfirmationU2]T = {s3}
o Cela signifie que l'ensemble des états dans
lesquels U2 est confirmé contient uniquement
s3.
87
État Situation
S0 Aucune réservation
S1 U1 est confirmé
S2 U2 est en attente
s3 U2 est confirmé
Dr. F. MEKAHLIA

![Diapositive 87 — capture du support](figures/page-087.png)

## Diapositive 88

PRINCIPE DE L'ALGORITHME
🞆 le rapport avec le Model Checking ?
🞆 Cette notation est fondamentale, car le Model
Checking consiste notamment à déterminer si les
états initiaux du système satisfont une
propriété.
🞆 Par exemple, si S0 représente l'ensemble des
états initiaux : M ⊨ φ
🞆 signifie que le système satisfait la propriété φ
🞆 Dans une structure de Kripke, cela revient
généralement à vérifier : S0 ∈ [φ]T
➢ Autrement dit, tous les états initiaux du
système doivent appartenir à l'ensemble des
états qui satisfont la formule. 88
Dr. F. MEKAHLIA

![Diapositive 88 — capture du support](figures/page-088.png)

## Diapositive 89

ÉTAPES DE L'ALGORITHME
1. Identifier toutes les sous-formules de la formule
CTL.
2. Les organiser selon leur taille, des plus simples aux
plus complexes.
3. Identifier les états qui satisfont les propositions
atomiques.
4. Calculer les états satisfaisant les formules logiques.
5. Calculer les états satisfaisant les opérateurs
temporels.
6. Réutiliser les résultats déjà calculés.
7. Retourner l'ensemble des états qui satisfont la
formule complète.
89
Dr. F. MEKAHLIA

![Diapositive 89 — capture du support](figures/page-089.png)

## Diapositive 90

CALCUL DES OPÉRATEURS TEMPORELS
🞆 Les opérateurs temporels de base de cet
algorithme sont: ∃X, ∃U et ∃G,Les autres
opérateurs peuvent être définis à partir de
ceux-ci.
1. Calcul de ∃X : [∃Xφ]T = Pre([φ]T)
Où Pre(F) désigne l'ensemble des états qui
possèdent au moins un successeur appartenant à
l'ensemble F.
90
Dr. F. MEKAHLIA

![Diapositive 90 — capture du support](figures/page-090.png)

## Diapositive 91

CALCUL DES OPÉRATEURS TEMPORELS
🞆 Les opérateurs temporels de base de cet
algorithme sont: ∃X, ∃U et ∃G,Les autres
opérateurs peuvent être définis à partir de
ceux−ci.
1. Calcul de ∃X : [∃Xφ]T = Pre([φ]T)
➢ Où Pre(F) désigne l'ensemble des états qui
possèdent au moins un successeur appartenant
à l'ensemble F.
➢ Autrement dit, un état satisfait ∃Xφ s'il existe
un état successeur qui satisfait φ .
91
Dr. F. MEKAHLIA

![Diapositive 91 — capture du support](figures/page-091.png)

## Diapositive 92

CALCUL DES OPÉRATEURS TEMPORELS
2- Calcul de ∃U :
[∃(φUμ]T
➢ L'algorithme commence par les états qui
satisfont μ puis ajoute progressivement les états
qui satisfont φ et qui possèdent un successeur
déjà ajouté.
➢ L'opération est répétée jusqu'à ce qu'aucun
nouvel état ne puisse être ajouté.
➢ On obtient un point fixe.
92
Dr. F. MEKAHLIA

![Diapositive 92 — capture du support](figures/page-092.png)

## Diapositive 93

CALCUL DES OPÉRATEURS TEMPORELS
3- Calcul de ∃G :
[∃Gμ]T
➢ L'algorithme commence par l'ensemble des états
qui satisfont μ, puis élimine progressivement les
états qui ne peuvent pas rester sur un chemin
infini composé uniquement d'états satisfaisant μ
➢ L'opération est répétée jusqu'à ce que
l'ensemble ne change plus.
➢ On obtient également un point fixe.
93
Dr. F. MEKAHLIA

![Diapositive 93 — capture du support](figures/page-093.png)

## Diapositive 94

CALCUL DES OPÉRATEURS TEMPORELS
4- Notion de point fixe :
▪ Un point fixe est atteint lorsque l'application
répétée d'une opération ne modifie plus le
résultat.
▪ Si F représente un ensemble d'états, on cherche
un ensemble F* tel que : f(F
∗
) = F
∗
▪ Cette notion est essentielle dans l'algorithme de
vérification de CTL, notamment pour les
opérateurs ∃U et ∃G.
94
Dr. F. MEKAHLIA

![Diapositive 94 — capture du support](figures/page-094.png)

## Diapositive 95

PSEUDO-CODE SIMPLIFIÉ DE
L'ALGORITHME CTL
▪ Le pseudo-code suivant illustre le principe général
de l'algorithme d'étiquetage. Il ne constitue pas une
implémentation complète [1]:
95

![Diapositive 95 — capture du support](figures/page-095.png)

## Diapositive 96

COMPLEXITÉ DE L'ALGORITHME CTL
❑ Selon [1], l'un des intérêts majeurs de l'algorithme
d'étiquetage est son efficacité en complexité:
O( R ∗ |φ|)
Où :
• R : est le nombre de transitions du système.
• |φ| : est la taille de la formule CTL.
❑ Le Model-Checking global de CTL peut donc être
effectué en temps polynomial, et plus précisément
en temps linéaire par rapport à la taille de la
formule et à celle du système de transition.
❑ Cette efficacité explique notamment l'importance
pratique de CTL dans la vérification formelle.
96
Dr. F. MEKAHLIA

![Diapositive 96 — capture du support](figures/page-096.png)

## Diapositive 97

COMPARAISON DES ALGORITHMES
97
Critère LTL CTL
Approche Temps linéaire Temps arborescent
Méthodes
présentées
Modèles ultimement
périodiques,
procédures de
décision
Algorithme
d'étiquetage
Complexité du
Model-Checking
général
PSPACE-complet P-complet
Particularité Raisonnement sur
les exécutions
Calcul des
ensembles d'états
Dr. F. MEKAHLIA

![Diapositive 97 — capture du support](figures/page-097.png)

## Diapositive 98

LE CONTRE-EXEMPLE DANS LE MODEL- CHECKING
❑ Lorsqu'une propriété n'est pas satisfaite par le
modèle, un algorithme de Model-Checking peut
fournir un comportement qui explique cette
violation.
❑ Ce comportement est appelé contre-exemple
(Counterexample).
❑ Il s'agit d'un chemin ou d'une exécution qui
démontre que la propriété demandée n'est pas
respectée.
98
Dr. F. MEKAHLIA

![Diapositive 98 — capture du support](figures/page-098.png)

## Diapositive 99

LE CONTRE-EXEMPLE DANS LE MODEL- CHECKING
❑ L'analyse du contre-exemple permet notamment
de :
• Localiser l'origine d'une erreur.
• Comprendre le comportement incorrect.
• Identifier les états impliqués dans la violation.
• Corriger le modèle ou le système.
• Relancer la vérification après correction.
❑ Le contre-exemple est donc un élément essentiel
de l'utilisation pratique des techniques de
Model-Checking.
99
Dr. F. MEKAHLIA

![Diapositive 99 — capture du support](figures/page-099.png)

## Diapositive 100

CONCLUSION GÉNÉRALE
❑ Les logiques temporelles constituent un cadre
formel permettant de décrire et de raisonner sur
le comportement dynamique des systèmes
informatiques.
❑ Les deux principales approches étudiées sont :
• LTL: qui permet de raisonner sur les propriétés
d'une exécution linéaire.
• CTL: qui permet de raisonner sur les différents
chemins possibles d'un système.
❑ Le Model-Checking permet ensuite de vérifier
automatiquement si un modèle satisfait une
propriété exprimée dans ces logiques.
100
Dr. F. MEKAHLIA

![Diapositive 100 — capture du support](figures/page-100.png)

## Diapositive 101

RÉFÉRENCES
➢ [1] Demri, Stéphane, Valentin Goranko, and Martin
Lange. Temporal logics in computer science: finite-state
systems. Vol. 58. Cambridge University Press, 2016.
➢ [2] Konnov, Igor. "Edmund M. Clarke, Thomas A.
Henzinger, Helmut Veith, and Roderick Bloem (eds):
Handbook of model checking: Springer International
Publishing AG, Cham, Switzerland, 2018, xxiv+ 1210 pp,
ISBN 978-3-319-10574-1 (Hardcover, 2.13 kg), ISBN 978-
3-319-10575-8 (eBook, PDF). https://doi. org/10.1007/978-
3-319-10575-8." (2019): 455-456.
➢ [3] BOUKALA, Mohand Cherif. Vérification formelle,
support de cours,
101

![Diapositive 101 — capture du support](figures/page-101.png)

## Diapositive 102

Merci ☺
102,,

![Diapositive 102 — capture du support](figures/page-102.png)
