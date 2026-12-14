# EvoXTV device intelligence

One global registry, brand-specific workspaces and separate hardware variants. UAS remains the internal engine.

548 catalog identifiers; 441 provisional brand mappings; 107 unresolved; 1 scoped physical reference; 13 firmware metadata records. These are not supported-device counts.

[Registry](registry.json) · [Entity schema](schema.json) · [Hardware and firmware](hardware.json) · [Brand workspaces](branches.json) · [Recurring discovery policy](automation.md) · [Searchable device database](../docs/site/devices.html).

Organization → brand → device → regional hardware variant → PCB/panel/SoC → firmware → kernel/Android build/drivers → tests/logs/issues. Preserve unknown values and conflicting source claims rather than filling them by inference. No cross-device firmware compatibility claim. Raw logs stay private.

Thanks to [Tellyscope Devices](https://github.com/man15h/tellyscope-devices) and [CleanYourTV](https://github.com/Gathin23/cleanyourtv). Pinned metadata only, no upstream package removal instructions executed. [MIT notices](../third_party/licenses/) · [Credits](../CREDITS.md).
