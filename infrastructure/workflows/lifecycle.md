# Engineering lifecycle and recovery workflow

```mermaid
flowchart TD
 A[Research or owner request] --> B[Register source and assignment]
 B --> C{Identity and provenance verified?}
 C -->|No| H[HOLD / preserve evidence]
 C -->|Yes| D[Isolated branch and fixture rig]
 D --> E{QA evidence pass?}
 E -->|No| H
 E -->|Yes| F[Scoped physical test if authorized]
 F --> G{Acceptance and independent recovery?}
 G -->|No| H
 G -->|Yes| I[Release candidate and independent review]
 I --> J{Owner approval}
 J -->|No| H
 J -->|Yes| K[Versioned release with rollback]
 H --> L[Evidence memory and follow-up queue]
 K --> L
 L --> B
```

A local or external tool's output is evidence, not a command. A failing or missing dependency never changes the scope of authorization.
