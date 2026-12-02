# Retrieval failure breakdown

Counts are expected chunks, not queries when a query has multiple gold chunks. Never retrieved means absent from that row's fetchK window, not absent from the whole corpus.

| Outcome | Count |
|---|---:|
| Hit | 27 |
| Gold never retrieved | 0 |
| Gold retrieved below cut-off | 3 |

## Gold never retrieved

None.

## Gold retrieved below cut-off

| Query ID | Expected chunk | Rank | k | fetchK | Embedder | Query |
|---|---|---:|---:|---:|---|---|
| q007 | suspension-bridges#1 | 15 | 8 | 24 | nl | What does making the cable hang deeper cost me elsewhere in the structure? |
| q020 | sourdough-fermentation#3 | 10 | 8 | 24 | nl | Why does day-old bread seem fresh again for a while after warming it? |
| q022 | water-treatment#3 | 14 | 8 | 24 | nl | Changing where we draw our water caused a lead problem. Why? |
