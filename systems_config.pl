:- module(systems_config, [weight/2, dti_limit/1]).

% Weights are percentages (sum not strictly enforced but recommended)
weight(credit, 40).
weight(dti, 30).
weight(fairness, 15).
weight(profitability, 15).

% DTI threshold percentage (e.g., 45 means 45%)
dti_limit(45).
