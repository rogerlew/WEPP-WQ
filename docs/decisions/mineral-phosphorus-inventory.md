# Mineral phosphorus inventory and daily exchange

Accepted for the native model, December 2026.

A 30-year Palouse wheat–fallow simulation gained 0.8363 kg P/ha beyond recorded inputs and outputs. Recording inventories around each process attributed +0.9135 kg/ha to mineral exchange alone. Repeated transfers near equilibrium were smaller than the numerical resolution of the active and stable stocks, which can hold thousands of kg P/ha per layer.

Store the active and stable mineral P pools and the two daily exchange amounts in 64-bit reals. Retain the labile pool's existing storage precision and the model's exchange rates, units, and timetable. When both exchanges withdraw active P, reserve its previously computed release to labile P before limiting the transfer to stable P. At high availability indices, limiting each withdrawal separately allowed a negative active pool and the subsequent zero floor created P.

These changes apply to all soils and managements. Small differences can propagate to downstream phosphorus outputs. The existing input and output formats remain compatible. Consumers linking against the parameter module must rebuild and use 64-bit inputs when summing these two stocks. Reverting requires rebuilding the previous solver and its coupling together.

Run `tests/check_phosphorus.sh` with GNU Fortran. It checks daily transfer direction and magnitude near equilibrium, 30 years of per-layer conservation with known labile input and removal, OFE isolation and the shared donor limit. End-to-end period and daily budget tolerances are unchanged.

A zero-P stress run also exposed a division by zero in the separate residue C:P calculation. For zero fresh plus labile P, the carbon-bearing residue uses the zero limit of the C:P response. Carbon-free residue has no P demand and contributes a neutral factor of one. The existing decay floor and fallow decay rule still apply. The regression exercises both zero-P cases with floating-point traps enabled.
