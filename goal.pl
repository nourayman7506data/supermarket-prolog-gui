% ------------------------------------------------------------
% items_total(+Items, -Sum)
% Calculates the sum of the database prices of all items.
% Fails if any item does not exist in the product database.
% ------------------------------------------------------------
items_total([], 0).
items_total([item(BarcodeID, Name) | Rest], Sum) :-
    product(BarcodeID, Name, Price),
    items_total(Rest, RestSum),
    Sum is Price + RestSum.

% ------------------------------------------------------------
% goal_state(+InitialState, +FinalState)
% Succeeds if FinalState is a completed purchase that started
% from InitialState.
% ------------------------------------------------------------
goal_state(state(_, _, StartBalance, _, _),
           state(Items, Total, Balance, paid, printed)) :-
    % 1. The state follows the agreed structure
    valid_state(state(Items, Total, Balance, paid, printed)),
    % 2. At least one product was scanned
    Items \= [],
    % 3. The total is calculated correctly
    Total > 0,
    items_total(Items, Sum),
    Total =:= Sum,
    % 4. The total was deducted from the balance
    Balance =:= StartBalance - Total.

% ------------------------------------------------------------
% goal_state(+State)
% Same check, using the balance of the default initial_state/1.
% Payment = paid and Receipt = printed are required.
% ------------------------------------------------------------
goal_state(State) :-
    initial_state(InitialState),
    goal_state(InitialState, State).

% ------------------------------------------------------------
% Test cases
% test_case(Name, State, ExpectedResult)
% ------------------------------------------------------------
test_case('Completed purchase',
    state([item(101, milk), item(102, bread)], 55, 145, paid, printed), true).
test_case('Not paid',
    state([item(101, milk), item(102, bread)], 55, 200, not_paid, not_printed), false).
test_case('Receipt not printed',
    state([item(101, milk), item(102, bread)], 55, 145, paid, not_printed), false).
test_case('No items',
    state([], 0, 200, paid, printed), false).
test_case('Wrong total',
    state([item(101, milk), item(102, bread)], 40, 160, paid, printed), false).
test_case('Balance not deducted',
    state([item(101, milk), item(102, bread)], 55, 200, paid, printed), false).
test_case('Unknown product',
    state([item(999, car)], 55, 145, paid, printed), false).

% Run all test cases:   ?- test_goal.
test_goal :-
    forall(test_case(Name, State, Expected),
           ( ( goal_state(State) -> Result = true ; Result = false ),
             ( Result == Expected -> Status = 'PASS' ; Status = 'FAIL' ),
             format('~w: ~w (result = ~w)~n', [Status, Name, Result]) )).
