# UAS resource accountability and stop-on-no-progress policy

Resource Meter 0.1 is a standalone, opt-in, standard-library Python accounting utility. Run from this directory:
`python -m unittest -v`
`python resource_meter.py example.json --append ledger.jsonl`

Eight local regression tests passed on 2026-12-14. Not deployed on TV or wired into ChatGPT internal telemetry. No network calls or new runtime dependencies. Use provider-reported token counts and billing records, actual watt-meter energy, separately supplied onsite/grid water, carbon factors, human time and explicit hardware costs. Do not double count included cloud energy in API charges or count cached input twice. Unknown values stay null; known cost subtotals are not total economic cost.

Reference scenarios use the OpenAI December 9, 2026 report on July 2026 ChatGPT/Codex traffic: 0.33 Wh median and 2.9 Wh mean energy; 0.002 mL median and 0.97 mL mean direct water; 0.91 mL median and 11 mL mean grid water (US sites only); 0.15 g median and 1.5 g mean CO2e (US sites only). Separate percentiles cannot be summed or treated as a measured job. Sample excludes training, construction, manufacturing and API traffic; water quality and local scarcity are not measured. https://openai.com/index/how-much-water-and-electricity-does-ai-use/

Optional future telemetry: OpenTelemetry GenAI input/output token counters (https://opentelemetry.io/blog/2026/genai-observability/), CodeCarbon local energy/emissions (https://docs.codecarbon.io/3.3/explanation/methodology/), ML.ENERGY benchmarks (https://ml.energy/leaderboard/). Do not install or expose telemetry by default. Track actual invoices and hardware power independently. No private prompts or credentials in ledger.

Prioritize new evidence, reuse pinned records, batch nonduplicative requests, stop unchanged tests, and hold on missing dependencies. Review incremental money/time/energy/water against the owner's roughly $80 alternative, recognizing native-TV repair has separate value. Never treat a missing measurement as zero. No automatic spend or environmental claim. Existing 130-task queue and DEV120 releases remain unchanged.
