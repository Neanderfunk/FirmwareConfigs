# Sammelliste für die nächsten Release Notes (v2025.1.x)

Stichpunkte seit `26122313sta`, aus denen die Release Notes des nächsten
Releases entstehen. Wird beim Release in `release-notes-<version>.md`
überführt und dann geleert.

## Beim Release: Geräteliste

Der Build legt sie als `site/geraete-<version>.md` neben die Images. Nach
`docs/geraete-<version>.md` kopieren, committen und in den Release Notes unter
"Wo es die Firmware gibt" verlinken:

```markdown
- **[Geräteliste](https://github.com/Neanderfunk/FirmwareConfigs/blob/v2025.1.x/docs/geraete-<version>.md)**:
  alle Modelle, für die es diese Version gibt, nach Hersteller sortiert.
```

Den Text über der Liste liefert `docs/geraeteliste-kopf.md`.
