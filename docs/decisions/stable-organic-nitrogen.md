# Stable organic soil nitrogen storage precision

Across a 39-year Palouse watershed simulation, 80 of 144 hillslope nitrogen ledgers exceeded the native period allowance. On element 48, which gained 0.32613 kg N/ha, per-transfer measurements attributed +0.32690 kg/ha to repeatedly rounding the stable organic nitrogen stock. On element 143 the stock rounding contributed −0.88298 kg/ha versus a total residual of −0.88290 kg/ha. These measurements reproduced the released ledger hashes.

Store stable organic N in 64-bit real values. Retain the exchange coefficients and flux precision and sum the stable inventory in 64-bit arithmetic in coupled consumers. On the same two hillslopes the isolated storage change gave −0.00033 and −0.00063 kg N/ha over 39 years. No fertilizer, water, phosphorus, reporting or acceptance-tolerance change is part of this storage decision.

Rebuild all chemistry clients against the changed parameter module. Run `tests/check_stable_organic_n.sh` to check both transfer directions earlier lost to rounding, an unchanged second OFE and a 39-year stable-stock readback. Native release qualification covers full nitrogen and phosphorus inputs, stocks and exports across contrasting sites.
