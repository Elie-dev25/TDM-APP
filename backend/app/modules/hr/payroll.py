"""Calcul de paie (fonctions pures, faciles à tester).

- IRPP (RG-116) : [(brut × 70 % − pension) × 12 − 500 000] sur barème annuel 10/15/25/35 %, ÷ 12
- CAC : 10 % de l'IRPP
- RAV, TDL (RG-117) : montants fixes par tranche de brut (table hr.tax_bracket)
Cas de contrôle : brut 150 000 → IRPP 5 703,33 ; brut 300 000 → IRPP 15 573,33.
"""
