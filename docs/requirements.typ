#set document(title: "PorygonAI_CdC_DAUGE_ALEXIS", author: "Alexis DAUGE")
#set page(paper: "a4", margin: 72pt)
#set text(font: "Carlito", size: 11pt, lang: "fr", hyphenate: false)
#set par(justify: true, leading: 8.36pt, spacing: 14.35pt)
#set list(marker: [★], indent: 18pt, body-indent: 7.6pt, spacing: 8.22pt)
#set smartquote(enabled: false)

#let bordeaux = rgb("#71092B")
#let reference(url, label) = link(url, underline(text(fill: rgb("#1155CC"), label)))
#let section(number, title) = {
  heading(outlined: true, numbering: none)[
    #if number != none {
      box(width: 36pt)[#box(width: 14.6pt, align(right, number))]
    }
    #title
  ]
}
#show heading: it => block(
  above: 0pt,
  below: 14.5pt,
  text(size: 16pt, weight: "bold", fill: bordeaux, it.body),
)

// Page de garde
#place(top + left, dy: 4.5pt, text(size: 14pt, weight: "bold")[DAUGE Alexis])
#place(top + left, dy: 23.5pt, text(size: 12pt, weight: "bold", style: "italic")[Groupe 2])
#place(top + right, dy: 9pt, image(
  "images/logo-inp-ensc.png",
  width: 166pt,
  alt: "Bordeaux INP ENSC",
))
#place(top + center, dy: 172pt, text(size: 17pt, style: "italic")[CO8SFPI0 - Cahier des charges V1])
#place(top + center, dy: 207pt, line(length: 98%, stroke: 1.5pt + luma(195)))
#place(top + center, dy: 242pt, text(size: 28pt, weight: "bold", style: "italic")[
  PROJET INFORMATIQUE INDIVIDUEL
])
#place(top + center, dy: 293pt, text(size: 28pt, weight: "bold", fill: bordeaux)[“PORYGON AI”])
#place(top + center, dy: 359pt, image(
  "images/illustration.png",
  width: 100%,
  alt: "Illustration de Pokémon et de leurs dresseurs",
))
#place(top + center, dy: 678pt, text(size: 14pt, weight: "bold", underline[15 janvier 2026]))

#set page(
  margin: (top: 77pt, rest: 72pt),
  footer: context align(right, str(counter(page).get().first() - 1)),
  footer-descent: 25pt,
)

#section([I.], [Contexte])
#set par(spacing: 20.35pt)

Pokémon Showdown est un simulateur de combats Pokémon qui permet à deux joueurs de s’affronter avec des équipes de six Pokémon. À chaque tour, ils choisissent une action, comme utiliser une attaque ou remplacer leur Pokémon actif, dans le but de mettre hors combat l’équipe adverse. La diversité des capacités, les interactions entre les types de Pokémon et la part de hasard rendent les décisions stratégiques complexes.

#v(-5pt)
#align(center, image("images/pokemon-showdown.png", width: 321pt, alt: "Capture d’un combat dans Pokémon Showdown"))
#v(29pt)

Contrairement à un jeu à information complète, chaque joueur ne connaît que partiellement l'équipe adverse. Certaines attaques, certains objets et certaines capacités ne sont révélés qu'au cours du combat. Par exemple, si un Pokémon adverse révèle une attaque de type Feu en début de partie, s'en souvenir permet d'éviter, plusieurs tours plus tard, d'envoyer un Pokémon vulnérable. Ce type de situation relève d'un processus de décision partiellement observable (POMDP).

Porygon AI consiste à développer des agents qui apprennent à jouer par renforcement : ils améliorent progressivement leur stratégie en interagissant avec leur environnement et en recevant des récompenses liées à leurs actions. Le premier axe étudie comment l'agent exploite les informations passées, qu'elles soient conservées explicitement ou représentées par une mémoire neuronale.

Le second axe porte sur l'organisation de l'apprentissage. Plutôt que de s'entraîner systématiquement contre des adversaires tirés selon une distribution fixe, l'agent pourrait privilégier ceux contre lesquels il progresse le plus, afin d'étudier si la sélection des expériences facilite l'acquisition de compétences. Ces deux axes s'inscrivent dans les recherches sur la mémoire et l'apprentissage autonome des équipes Mnemosyne et Flowers d'Inria Bordeaux.

*Problématique :* comment la mémoire et l'apprentissage autonome influencent-ils l'acquisition de compétences et la prise de décision dans un environnement partiellement observable ?

#pagebreak()
#section(none, [Objectifs])
#set par(spacing: 14.35pt)

L’objectif est de surpasser des joueurs de référence et d’étudier deux aspects du fonctionnement des agents : la mémoire pendant le combat et l’organisation de leur entraînement. Le projet se limite à la génération 5 (649 Pokémons différents), au format Random Battle en combat simple (Singles).

*R* (aléatoire) et *H* (heuristique) servent de références sans apprentissage. *A0* à *A7* utilisent l’apprentissage par renforcement (RL). *A0* apprend en ajustant les paramètres de son réseau à partir des récompenses reçues. Il conserve ainsi les connaissances acquises, mais prend ses décisions uniquement à partir de l’observation courante, sans mémoriser les événements des tours précédents.

#v(34pt)
#block[
  #set text(size: 9pt)
  #set par(justify: false, leading: 3.6pt)
  #table(
    columns: (60.75pt, 65.25pt, 164.25pt, 157.5pt),
    rows: (19.5pt, 19.5pt, 19.5pt, 19.5pt, 19.5pt, 26.25pt, 26.25pt, 26.25pt, 26.25pt, 32.25pt, 26.25pt),
    align: center + horizon,
    fill: (_, y) => if y == 0 { luma(217) } else if y in (7, 10) { luma(239) },
    inset: (x: 4pt, y: 1pt),
    stroke: 0.6pt,
    table.header([*Agent*], [*Apprentissage*], [*Mémoire du combat*], [*Rôle*]),
    [*R*], [Non], [Aucune], [Joueur aléatoire de référence],
    [*H*], [Non], [Sans mémoire temporelle], [Joueur heuristique de référence],
    [*A0*], [RL], [Sans mémoire temporelle], [Politique réactive de référence],
    [*A1*], [RL], [Explicite (tracker)], [Mémoriser les informations révélées],
    [*A2*], [RL], [Réseau à réservoir (ESN)], [Mémoire récurrente à connexions fixes],
    [*A3*], [RL], [Réseau récurrent (GRU)], [Mémoire entrainable],
    [*_A4_*], [_RL_], [Tracker + inférence bayésienne], [Inférence des informations cachées],
    [*A5*], [RL], [Réservoir évolué], [Optimisation des propriétés du réservoir],
    [*A6*], [RL], [Réservoir (ESN)], [Politique conditionnée par des buts \ autonomes],
    [*_A7_*], [_RL_], [Selon A2 ou A4], [Planification Monte-Carlo (MCTS)],
  )
]
#v(12pt)

Le curriculum d’apprentissage désigne la manière de choisir les situations d’entraînement. Dans le curriculum fixe (*C-FIX*), avant chaque combat d’entraînement, un adversaire est sélectionné aléatoirement parmi un ensemble de joueurs de référence, selon des probabilités qui restent constantes durant l’apprentissage. Dans le curriculum adaptatif (*C-LP*, fondé sur le progrès d’apprentissage), les adversaires contre lesquels l’agent progresse le plus sont privilégiés, tout en conservant une part d’exploration. Ces deux méthodes peuvent s’appliquer au même agent.

Le socle minimal comprend *R*, *H*, *A0* et *A1*. Les objectifs scientifiques principaux sont *A2*, *A3* et la comparaison des curriculums. *A4* à *A7* sont des extensions selon la faisabilité. *A6* explore le choix autonome de buts (*C-GOAL*), au-delà du choix des adversaires.

Les deux axes s’inspirent de Mnémosyne et Flowers, notamment #reference("https://arxiv.org/abs/2312.06695", [Evolving Reservoirs for Meta Reinforcement Learning]). La planification Monte-Carlo (*A7*), inspirée de #reference("https://dspace.mit.edu/entities/publication/89cd31d6-872c-47f9-8050-e2878e0fc666", [Winning at Pokémon Random Battles Using Reinforcement Learning]), nécessite de simuler des états possibles sans connaître les informations cachées.

#pagebreak()
#section([II.], [Méthode d’évaluation])

L’évaluation étudiera l’intérêt de l’apprentissage par renforcement, de la mémoire et du choix des adversaires. Des essais préliminaires permettront d’ajuster le protocole avant les expériences de comparaison.

Pour isoler l’effet de la mémoire, A0 à A3 partageront autant que possible le même algorithme, les mêmes récompenses, les mêmes informations instantanées et les mêmes actions légales. A0 ne recevra aucun historique du combat. La mémoire des autres agents sera réinitialisée à chaque combat. Les différences de taille des réseaux et les connaissances supplémentaires seront documentées.

Les agents comparés utiliseront le même nombre de parties d’entraînement et seront testés face aux mêmes adversaires, sans modifier leurs paramètres. Les graines aléatoires (qui initialisent les tirages) seront distinctes pour l’entraînement et le test. Le nombre de combats et de répétitions sera déterminé en J2, selon les essais, les ressources et la précision recherchée.

#v(52pt)
Les expériences s’organiseront autour des comparaisons suivantes :
- *Apprentissage :* comparer R et H, puis A0 à ces deux références, pour mesurer l’intérêt d’une stratégie apprise.
- *Mémoire :* comparer A0 à A1 et A2 pour mesurer l’apport d’informations mémorisées pendant le combat.
- *Type de mémoire :* comparer A1, A2 et A3 selon les architectures disponibles, notamment le réservoir fixe et le réseau récurrent entraînable.
- *Curriculum :* entraîner A0 avec C-FIX puis C-LP dans des expériences distinctes. Reproduire cette comparaison avec A2, si possible, pour étudier l’interaction entre mémoire et curriculum.

#v(38pt)
Les performances seront évaluées à l’aide des indicateurs suivants :
- *Niveau de jeu :* taux de victoire face à chaque adversaire et score Elo, qui tient compte du niveau des adversaires.
- *Progression :* évolution des performances au fil des parties, représentée par les courbes d’apprentissage.
- *Fiabilité statistique :* variabilité entre entraînements et intervalles de confiance.
- *Coût de calcul et complexité :* temps d’entraînement, temps de décision et nombre de paramètres entraînables.
- *Qualité des décisions :* analyse des erreurs, notamment celles liées à l’utilisation des informations révélées lors des tours précédents.

#v(18pt)
Les extensions feront l’objet de comparaisons ciblées si elles sont réalisées. Les configurations, incidents, limites et résultats négatifs seront conservés pour permettre une interprétation rigoureuse et reproductible.

#pagebreak()
#section([III.], [Planification prévisionnelle])

#v(22pt)
Les axes J0 à J8 suivent une progression indicative, détaillée dans le planning prévisionnel associé. La stabilité du socle RL prime sur la multiplication des agents ; approfondissement et extensions seront arbitrés avec le tuteur selon les résultats, le calcul et les apprentissages.
- *J0* : installer le simulateur, développer R et mesurer le débit de parties.
- *J1* : formaliser le POMDP, les observations, les récompenses et les interfaces modulaires.
- *J2* : développer H, tester le pipeline et définir le protocole statistique ainsi que le curriculum fixe C-FIX.
- *J3* : développer, entraîner et évaluer A0, puis stabiliser le socle RL.
- *J4* : implémenter le tracker A1 et comparer ses performances à celles d’A0.
- *J5* : étudier, développer et évaluer A2 (ESN), puis A3 (GRU) selon la faisabilité.
- *J6* : formaliser, implémenter et évaluer le curriculum C-LP, d’abord sur A0 puis sur A2 si \ possible.
- *J7 :* explorer, selon la faisabilité, A4 (inférence à partir de la mémoire), A5 (propriétés du réservoir), A6 (buts autonomes) et A7 (planification exploitant les informations mémorisées ou inférées).
- *J8* : analyser les résultats, garantir leur reproductibilité et préparer le rapport et la \ soutenance.

#v(16pt)
Le cadrage C0, la formation et la veille T1, les formalisations Lean L1–L3 et la documentation D1 sont transversaux. Les durées d’apprentissage, d’implémentation et de calcul restent incertaines.

#v(16pt)
Les jalons M1 à M7 structurent les remises et les suivis ; M3, M5 et M5b restent ajustables :
- *M1 (15 janvier) :* dépôt du cahier des charges.
- *M2 (22 janvier) :* attribution du tuteur et validation du périmètre.
- *M3* : point de suivi avec le tuteur, présentation des travaux réalisés et difficultés rencontrées.
- *M4 (12 mars) :* remise du livrable intermédiaire.
- *M5* : bilan scientifique et ajustement des priorités selon les résultats, les ressources et l’avancement.
- *M5b* : bilan des expériences et transition vers la restitution des résultats avant le rendu final.
- *M6 (28 avril) :* remise du livrable final.
- *M7 (29 et 30 avril)* : soutenance du projet.

#v(16pt)
Le planning sera révisé avec le tuteur selon les contraintes techniques, les autres rendus et les résultats. Les extensions ne devront pas compromettre la synthèse finale.

#v(20pt)
*Planning détaillé :* #link(
  "https://docs.google.com/spreadsheets/d/1_tS0i4re34XfkfL5pi9OzO4APxobJoFUPhSlspMplSk/edit?usp=sharing",
  box(fill: luma(232), radius: 2pt, inset: (x: 5pt, y: 2pt))[*V0_PLANNING_PREVISIONNEL*],
)
