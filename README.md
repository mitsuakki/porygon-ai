<p align="center">
  <img src="docs/images/illustration.png" width="144" alt="Porygon battle sprite">
</p>

# Porygon AI

**What should a reinforcement learning agent remember between turns of a Pokémon battle?** Porygon AI will compare three ways of carrying evidence through a battle on Pokémon Showdown: a record of revealed facts, a fixed recurrent reservoir, and a recurrent state learned from experience.

**Project status** - Research design - Generation 5 - Random Battle Singles (`gen5randombattle`)

## One switch, four different decisions

Suppose an opposing Starmie uses Ice Beam and switches out. Several turns later it returns, and Dragonite is one of your legal switches. Ice Beam matters because Dragonite is weak to Ice. Can the agent use the evidence it saw earlier?

| Agent | What reaches the policy when Starmie returns? |
| --- | --- |
| **A0 - Reactive** | The current matchup. A0 can learn that Starmie *might* carry Ice Beam. Two battles with identical current observations produce the same action distribution, even if Starmie revealed different moves earlier. |
| **A1 - Explicit tracker** | The current matchup plus a record keyed to the opposing Pokémon. The Ice Beam reveal stays attached to Starmie across switches. The policy learns how much weight to give it. |
| **A2 - Echo state network (ESN)** | The current matchup plus a reservoir vector updated at each decision. The reveal can influence that vector. Whether the readout can still recover it after several switches is an experimental question. |
| **A3 - Gated recurrent unit (GRU)** | The current matchup plus a learned hidden state. Training can teach the gates to retain move information across switches when it improves later decisions. |

## What the agent can access

At each decision, all four agents receive the same input: the player's own team information, the visible opposing active Pokémon, public field conditions, and the ordered battle events visible since the previous decision. Each agent chooses among the moves and switches currently legal for its side. A forced switch is a decision too.

The boundary between **new evidence** and **remembered evidence** matters. Every agent sees Ice Beam when Starmie uses it. At a later decision, the shared input does not repeat the old move reveal or supply the accumulated battle log. The simulator's private opponent team, unrevealed moves and items stay outside the policy input.

| Memory | Update at each decision | What training changes |
| --- | --- | --- |
| A1 | Apply public events to a per-opponent table of observed moves, last known HP and status, and item or ability evidence. Preserve unknown values and distinguish an item reveal from later item loss. | Policy and value heads. The tracker follows explicit update rules. |
| A2 | Mix the previous reservoir state with a nonlinear projection of the new input and recurrent state. Leak rate, reservoir size and recurrent weight scale control the dynamics. | Policy and value readouts. Input and recurrent reservoir weights stay fixed within a run. |
| A3 | Pass the same input through a GRU. Its gates determine how much of the previous state survives each update. | Recurrent weights and prediction heads, trained on ordered sequences of battle decisions. |

All battle-specific memory resets between matches. A trained policy carries its learned parameters into the next match.

### From observation to action

Follow one branch for one decision. Each learned agent receives the current observation directly. A1–A3 also pass their updated memory to their own policy. The fact table, reservoir vector and GRU state persist until the battle ends.

```mermaid
flowchart TD
    O["Current observation and new public events"]
    O --> A0["A0: Use current input only"]
    O --> A1["A1: Update facts about each opponent"]
    O --> A2["A2: Update the fixed reservoir"]
    O --> A3["A3: Update the GRU hidden state"]

    A0 --> P0["Score actions from the observation"]
    A1 --> P1["Score actions using recorded facts"]
    A2 --> P2["Score actions with the trained readout"]
    A3 --> P3["Score actions with the trained policy head"]

    P0 --> M["Apply the legal action mask"]
    P1 --> M
    P2 --> M
    P3 --> M
    M --> X["Choose a legal move or switch"]
```

The scripted baselines keep no battle memory.

```mermaid
flowchart TD
    L["Legal moves and switches"] --> R["R: Sample uniformly"]
    L --> H["H: Rank choices using matchup rules"]
    O["Current visible matchup"] --> H
    R --> X["Play the selected action"]
    H --> X
```

## How the comparison will work

The first evaluation will compare A0 against a uniform random legal-action agent (**R**) and a hand-written matchup heuristic (**H**). A1, A2 and A3 will then face the same evaluation opponents as A0. The learning algorithm, reward, action mask and training battle budget will be shared across the learned agents.

**Primary measure:** win rate per opponent on held-out battle seeds, with uncertainty across independent training runs. Learning curves will show how many battles each agent needs. Training time, decision latency and trainable parameter counts will put differences in win rate in context.

**Memory check:** compare decisions in paired histories with the same current input but different earlier reveals. In the Starmie example, measure whether revealing Ice Beam changes the probability assigned to switching in Dragonite. This tests whether history affects the decision. Match outcomes test whether that change helps.

### Does the choice of training opponent matter?

Under **C-FIX**, the agent samples opponents from a fixed distribution. Under **C-LP**, sampling weights follow recent changes in win rate against each opponent, with a minimum sampling probability so every opponent remains in the pool. The planned comparison starts with A0 under both curricula and repeats with A2 if resources allow. Evaluation uses the same fixed opponents in both conditions.

## Possible extensions

| Agent | Research question |
| --- | --- |
| A4 - Bayesian tracker | Can a posterior over plausible Random Battle sets turn observed moves into better estimates of unrevealed threats? |
| A5 - Evolved reservoir | Can evolutionary search find reservoir settings that retain strategically relevant events for longer? |
| A6 - Goal-conditioned ESN | How does autonomous selection of training objectives interact with battle memory? |
| A7 - Search | Does Monte Carlo tree search improve decisions when hypothetical opponent sets are sampled from a belief model consistent with public evidence? |

The proposed extensions reuse the same player-visible evidence. A7 would additionally need a sampler for hidden sets consistent with that evidence.

```mermaid
flowchart TD
    O["Current observation and new public events"]
    O --> A4["A4: Update beliefs about hidden sets"]
    O --> A5["A5: Update the evolved reservoir"]
    O --> A6["A6: Update the goal-conditioned agent's reservoir"]
    O --> A7["A7: Update battle memory or beliefs"]

    A4 --> P4["Score actions using set probabilities"]
    A5 --> P5["Score actions with the trained readout"]
    A6 --> P6["Score actions for the selected goal"]
    A7 --> P7["Compare actions by simulating sampled sets"]

    P4 --> X["Choose a legal move or switch"]
    P5 --> X
    P6 --> X
    P7 --> X
```

## Project

Alexis DAUGE - Individual computer science project (CO8SFPI0)

## References

- Battle simulator and format: [Pokémon Showdown](https://pokemonshowdown.com/).
- Reservoir design and evolution: [Evolving Reservoirs for Meta Reinforcement Learning](https://arxiv.org/abs/2312.06695).
- Prior work on battle agents: [Winning at Pokémon Random Battles Using Reinforcement Learning](https://dspace.mit.edu/entities/publication/89cd31d6-872c-47f9-8050-e2878e0fc666).
