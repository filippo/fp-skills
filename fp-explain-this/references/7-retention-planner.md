# 7. Retention Planner — spaced repetition

Convert the material into retrieval practice.

Deliver:
- **10 Q&A pairs** built for active recall: the question must force retrieval, not recognition. No yes/no, no questions that contain their own answer, one idea per card.
- **A spaced-repetition schedule** on days 1, 3, 7, 14, 30, saying what to review at each checkpoint (not just "review everything").
- **A 2-line summary** that reloads the whole topic fast — dense enough to be a real index into the material.

If the material is long, choose the ten highest-leverage ideas and say what you left out and why.

## Anki export

At the end, offer (one line, don't produce it unasked) to export the cards as a file Anki can import. If the user accepts, or asked for Anki up front, write `<topic-slug>-anki.txt` in the current directory (or where the user says), UTF-8, in this exact shape:

```
#separator:Tab
#html:false
#notetype:Basic
#deck:<Topic>
#tags:<topic-slug>
#columns:Front	Back
<question 1>	<answer 1>
<question 2>	<answer 2>
```

Rules:
- One card per line, exactly one tab between Front and Back. The header lines use a literal tab in `#columns:`.
- Write the cards in the same language used in the session.
- Keep each field on one line and free of tabs. If a field truly needs a line break, a tab or a double quote, wrap the whole field in double quotes and double any inner quote (`"say ""hi"""`).
- `<topic-slug>` is lowercase, hyphenated, no spaces (it is used as a tag, and Anki tags cannot contain spaces).

Tell the user how to import it: Anki → File → Import → pick the file. File headers need Anki 2.1.54 or later. `#deck` and `#notetype` only preset an existing deck or note type, so they may need to choose the deck in the import dialog.
