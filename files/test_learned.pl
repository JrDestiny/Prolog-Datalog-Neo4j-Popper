% Tests learned rules on integers that were NOT in the training set (65-130)
% Run:  swipl -q -g run_tests -t halt test_learned.pl
:- consult('bk_full.pl').
:- consult('learned_rules.pl').
:- consult('truth.pl').

classes([prime_power, semiprime, sphenic, square_free]).

verdict(C, N, R) :-
    ( truth(C, N)  -> E = true ; E = false ),
    ( call(C, N)   -> G = true ; G = false ),
    ( E == G -> R = ok ; R = wrong ).

run_tests :-
    classes(Cs),
    format("Held-out integers 65..130 (never used for training)~n"),
    forall(member(C, Cs),
        ( findall(N, between(65, 130, N), All), length(All, Total),
          findall(N, (between(65, 130, N), verdict(C, N, wrong)), Wrong),
          length(Wrong, W), Ok is Total - W,
          format("  ~w~t~14|~d/~d correct, misclassified: ~w~n", [C, Ok, Total, Wrong]) )),
    nl, format("Common dataset (integers 66, 70, 77, 105, 121 are unseen; the others were in training)~n"),
    forall(member(N, [7, 12, 15, 16, 27, 30, 36, 42, 49, 60, 66, 70, 77, 105, 121]),
        ( findall(C, (member(C, Cs), call(C, N)), L),
          format("  ~w~t~6|~w~n", [N, L]) )).
