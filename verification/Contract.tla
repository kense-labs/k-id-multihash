---- MODULE Contract ----
\* sync: 7121072f1d4a1f1ef200f05d714b23649f5e2fb3
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@7121072
\* anchor accepted: verification/model.k:5@7121072
\* anchor post: verification/model.k:5@7121072
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {5,9,14,18}
Observed == {5,9,14,18}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@7121072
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
