---- MODULE Contract ----
\* sync: a6eae231a9cb87ce7e3f2843e22b1bb9b6ac4ef2
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@a6eae23
\* anchor accepted: verification/model.k:5@a6eae23
\* anchor post: verification/model.k:5@a6eae23
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {5,9,14,18,28}
Observed == {5,9,14,18,28}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@a6eae23
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
