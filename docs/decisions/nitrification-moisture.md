# Nitrification moisture breakpoint

The Cook Farm audit found that the conventional field's 100 mm surface layer received the full nitrification moisture factor at the plant wilting point. The September 2021 implementation (302f880, SRC/nitvol.f) placed the breakpoint one quarter of available water capacity above wilting. The rewritten routine (a5eba5d) used a minus sign when expanding the breakpoint into total-water coordinates. For the Cook layer that gave −3.475 mm instead of 18.125 mm.

On December 7, 2026, the study operator approved correcting the sign in the project conversation. Codex implemented the correction. With total-water field capacity FC and wilting-point water WP, the linear branch reaches one at WP + 0.25 × (FC − WP), or 0.25 × FC + 0.75 × WP. This restores continuity and agrees with the historical ramp. Changing the fertilizer calendar or the denitrification gate would address separate hypotheses.

Run tests/check_nitrogen_partition.sh to check the production reaction at wilting, halfway up the ramp, at the breakpoint and at field capacity. The regression fails against the parent revision.

## Conventional Cook Farm replay

Both runs used the Cook conventional deck, the same climate, an August 20 application of 168 kg N/ha and Forest 80180a224 with its chemistry budget hooks. The correction was active from the simulation start in 2010. The traced run reproduced the corrected uninstrumented daily chemistry, nitrogen budget and water balance byte for byte.

| Profile result | Original | Corrected |
| --- | ---: | ---: |
| August 20–29 nitrification (kg N/ha) | 123.04 | 0.00 |
| August 20–29 denitrification (kg N/ha) | 77.88 | 1.11 |
| August 20–29 volatilization (kg N/ha) | 6.41 | 13.24 |
| August 20–October 14 denitrification (kg N/ha) | 170.55 | 141.16 |
| August 20–October 14 volatilization (kg N/ha) | 8.31 | 35.50 |
| Water-year 2016 evapotranspiration (mm) | 293.81 | 371.53 |

The corrected seven-year nitrogen ledger closed within 0.001 kg N/ha. The corrected preplant gas loss is still large. This replay isolates the nitrification change and cannot validate the denitrification or ammonia-loss rates. Release qualification should check other soils with nonzero wilting-point storage. Reverting the sign restores the prior dry-soil behavior.
