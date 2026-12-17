# Pack authoring template

Use this file as a checklist, not as an installable pack. Copy it to `<pack-id>.md` in this directory and replace every placeholder. The gate ignores this template when validating pack metadata and rules.

## Required metadata

The first four bullet lines of a real pack must be exactly these keys with non-empty values:

```markdown
- pack: <lowercase-kebab-id matching the file name without .md>
- status: seed
- applies-when: <observable project condition plus the requirement that design selected the pack>
- source: <original-synthesis statement and any registered general references>
```

`status` is `seed` for a new, lightly exercised pack or `stable` once it has been used and reviewed in real work. Never claim `stable` without that evidence.

## Suggested file skeleton

```markdown
# <Display name> practice pack

- pack: <id>
- status: seed
- applies-when: <condition>
- source: <provenance>

One paragraph: how this layers on the universal baseline, that it is optional,
and that stricter project configuration wins.

## Rules

### XXX-01 <Actionable imperative title>

- **Do:** <What to do, specific to the stack.>
- **Check:** <What to inspect or run to know it was done.>
- **Example:** <A short concrete illustration.>   (or **Counter-example:**)

## Sources and ownership

<Original synthesis statement; no copied text, no unregistered external links.>
```

## Author checklist

1. Choose a short uppercase prefix (for example `GO`, `JAVA`, `RUST`) and never reuse an ID already in the universal guides or another pack. IDs are checked globally and must match `PREFIX-01`.
2. Keep each rule to one main idea with a concrete Do, Check and at least one Example or Counter-example. Prefer portable practice over one framework's current API when a version could drift; cite official documentation when checked, and register external links in `docs/ATTRIBUTION.md` first.
3. Do not copy text from a book, article or another project's guide. Write an original synthesis and record its provenance. Tool names are examples, not mandatory dependencies or endorsements.
4. Link the new pack from [the practice hub](../README.md#technology-packs), set its `applies-when`, and update the hub summary. Stage skills need not change because packs are selected in design and loaded later.
5. Run `bash gates/check-practices.sh` and `bash gates/all.sh`. Add or extend regression fixtures if the pack adds a new structural case; ask an independent reviewer to check accuracy for the stack.
