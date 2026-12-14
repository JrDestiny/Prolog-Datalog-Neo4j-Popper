head_pred(sphenic,1).
body_pred(num_distinct,2).
body_pred(total_exp,2).
body_pred(max_exp,2).
body_pred(one,1).
body_pred(two,1).
body_pred(three,1).

type(sphenic,(int,)).
type(num_distinct,(int,count)).
type(total_exp,(int,count)).
type(max_exp,(int,count)).
type(one,(count,)).
type(two,(count,)).
type(three,(count,)).

direction(sphenic,(in,)).
direction(num_distinct,(in,out)).
direction(total_exp,(in,out)).
direction(max_exp,(in,out)).
direction(one,(in,)).
direction(two,(in,)).
direction(three,(in,)).

max_vars(4).
max_body(4).
max_clauses(1).
