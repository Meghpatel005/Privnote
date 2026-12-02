# Retrieval eval — recall@8 (FR-D2)

| setting | fetch | cut | mean recall | hit rate |
|---|---|---|---|---|
| production | 8 | 8 | 0.967 | 0.967 |
| wide fetch, same cut | 24 | 8 | 0.900 | 0.900 |
| candidate pool | 24 | 24 | 1.000 | 1.000 |

- corpus: 12 documents, 48 chunks
- queries: 30
- embedder: nl (apple-nl-sentence)
- wide-fetch gain: -0.067
- reranker headroom: 0.100
- gold below cut but inside pool: 3/30
- gold missing from pool: 0/30

## Cut sweep (fetch 24)

What simply returning more chunks would buy, with no reranker at all.

| cut | mean recall |
|---|---|
| 4 | 0.833 |
| 8 | 0.900 |
| 12 | 0.933 |
| 16 | 1.000 |
| 20 | 1.000 |
| 24 | 1.000 |

## Per-query gold rank in the 24-candidate window

| rank | query |
|---|---|
| 1 | How long will green coffee keep in the warehouse before it goes flat and loses sweetness? |
| 2 | What proportion of a roast should happen after the beans crack, for filter? |
| 1 | Why does espresso need a longer rest after roasting than brewed coffee? |
| 2 | My hive has already built queen cells. What is the best response now? |
| 4 | How do I quantify the parasite load and when is treatment justified? |
| 3 | Why would a colony die of hunger when there is still food in the box? |
| 15 | What does making the cable hang deeper cost me elsewhere in the structure? |
| 1 | If the 1940 collapse was not the wind matching a natural frequency, what was it? |
| 1 | How is rusting inside the main cable prevented on a modern span? |
| 1 | Why does some molten rock pour out quietly while other magma detonates? |
| 2 | What actually causes most of the deaths in a large explosive eruption? |
| 2 | Which volcanic threat can arrive with no eruption happening at all? |
| 3 | Can a vaccine be destroyed by being kept too cold rather than too warm? |
| 3 | Why can't I take coolant packs straight from the freezer and pack them? |
| 1 | The alarm logged an out-of-range reading overnight. Do I discard the stock? |
| 3 | Why is a big dish still so blurry compared with a small optical telescope? |
| 1 | How is a usable picture recovered when the array only samples part of the plane? |
| 2 | How do I make my loaf taste sharper and more vinegary rather than mild? |
| 1 | Why is following the timing in a bread recipe unreliable in my kitchen? |
| 10 | Why does day-old bread seem fresh again for a while after warming it? |
| 4 | How are suspended particles removed when they are far too small to settle out? |
| 14 | Changing where we draw our water caused a lead problem. Why? |
| 1 | Why do two typefaces set at the same nominal size look so different in scale? |
| 1 | Why do paragraphs from TeX look more evenly spaced than from a browser? |
| 7 | Why was working out east-west position at sea so much harder than north-south? |
| 1 | How does a measured star altitude become a line drawn on the chart? |
| 4 | Why is it harmful to charge a battery quickly when it is cold? |
| 3 | Why can't the remaining charge be judged from terminal voltage on LFP cells? |
| 5 | What allows a fire burning along the ground to get up into the treetops? |
| 2 | What is the main risk to people downstream once the flames are out? |
