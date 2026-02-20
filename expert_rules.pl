:- module(expert_rules, [evaluate_application/4]).

:- use_module(systems_config).

% Evaluate application: compute DTI, weighted score, decision and explanation
evaluate_application(App, Decision, ScoreRounded, Explanation) :-
    Income = App.get(income, 0),
    Expenses = App.get(expenses, 0),
    Debt = App.get(debt, 0),
    LoanAmount = App.get(loan_amount, 0),
    Period = App.get(period_months, 12),
    (Income =:= 0 -> DTI = 999 ; DTI is ((Expenses + Debt + (LoanAmount/Period)) / Income) * 100),
    dti_limit(Limit),
    % Credit normalization (assume score out of 850)
    CreditRaw = App.get(credit_score, 600),
    CreditNorm is (CreditRaw / 850) * 100,
    % component scores (0..100)
    CreditScoreC = CreditNorm,
    DtiScoreC is max(0, 100 - DTI),
    % fairness & profitability simple heuristics
    FairnessC = (AgeScore is (min(65, max(18, App.get(age,30))) / 65) * 100, AgeScore),
    ProfitabilityC = min(100, (LoanAmount / max(1, Income)) * 100),
    % weights
    weight(credit, Wc), weight(dti, Wd), weight(fairness, Wf), weight(profitability, Wp),
    TotalWeight is Wc + Wd + Wf + Wp,
    Score is ((CreditScoreC * Wc) + (DtiScoreC * Wd) + (FairnessC * Wf) + (ProfitabilityC * Wp)) / TotalWeight,
    ScoreRounded is round(Score),
    % Decision rules
    (   DTI > Limit -> Decision = "rejected", Explanation = "Rejected due to DTI ratio exceeding configured limit"
    ;   ScoreRounded >= 70 -> Decision = "approved", Explanation = "Approved: applicant meets score and DTI requirements"
    ;   ScoreRounded >= 50 -> Decision = "conditional approved", Explanation = "Conditionally approved: some risk factors identified; consider collateral or co-signer"
    ;   Decision = "rejected", Explanation = "Rejected: risk score below acceptable threshold"
    ).
