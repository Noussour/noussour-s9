# Chapitre 6 — Logiques temporelles et technique de model-checking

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
