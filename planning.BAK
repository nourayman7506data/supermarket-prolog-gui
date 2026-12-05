% ============================================================
% planning.pl
% Member 7: Planning Rules, Testing & Integration
%
% Automatically loads all team modules:
%   actions.pl  : Product DB & Action Representation
%   state.pl    : Unified State Structure & Validation
%   scanning.pl : scan_item/3 & verify_price/3
%   payment.pl  : update_customer_balance/2
%   receipt.pl  : print_receipt/2
%   goal.pl     : goal_state/1 & goal_state/2
% ============================================================

:- consult(actions).
:- consult(state).
:- consult(scanning).
:- consult(payment).
:- consult(receipt).
:- consult(goal).

% ------------------------------------------------------------
% scan_all(+Barcodes, +State, -NewState, -Actions)

% Verifies price and scans each barcode in order.
% ------------------------------------------------------------
scan_all([], State, State, []).
scan_all([B | Rest], S0, S, [verify_price(B), scan_item(B) | Actions]) :-
    action(verify_price(B), S0, S1),
    action(scan_item(B), S1, S2),
    scan_all(Rest, S2, S, Actions).

% ------------------------------------------------------------
% plan(+InitialState, +Barcodes, -FinalState, -Actions)
% Generates and executes a valid plan to reach the goal state
% starting from any valid initial state.
% ------------------------------------------------------------

% Case 1: Already at the goal state (no actions needed)
plan(State, [], State, []) :-
    valid_state(State),
    goal_state(State).

% Case 2: Paid state awaiting receipt printing only
plan(Initial, [], Final, [print_receipt]) :-
    Initial = state(Items, Total, _, paid, not_printed),
    valid_state(Initial),
    Items \= [],
    Total > 0,
    action(print_receipt, Initial, Final).

% Case 3: Unpaid state -> scan items, pay, print receipt, verify goal
plan(Initial, Barcodes, Final, Actions) :-
    Initial = state(_, _, _, not_paid, not_printed),
    valid_state(Initial),
    scan_all(Barcodes, Initial, Scanned, ScanActions),
    action(update_customer_balance, Scanned, Paid),
    action(print_receipt, Paid, Final),
    goal_state(Initial, Final),
    append(ScanActions, [update_customer_balance, print_receipt], Actions).


% ============================================================
% Sample Valid Queries (Requirement 6)
% Load only this file in SWI-Prolog: ?- [planning].
% ============================================================

% Query 1: Full successful checkout from default initial state
% Customer has 200 EGP, scans milk (35) and bread (20), pays 55, prints receipt.
% ?- initial_state(S0), plan(S0, [101, 102], FinalState, Actions).
% Expected:
% Prints formatted receipt, then:
% FinalState = state([item(101, milk), item(102, bread)], 55, 145, paid, printed),
% Actions = [verify_price(101), scan_item(101), verify_price(102), scan_item(102), update_customer_balance, print_receipt].

% Query 2: Starting from an already-paid mid-checkout state (Any Initial State)
% Customer already scanned & paid for juice (25), only receipt printing remains.
% ?- plan(state([item(103, juice)], 25, 175, paid, not_printed), [], FinalState, Actions).
% Expected:
% Prints formatted receipt, then:
% FinalState = state([item(103, juice)], 25, 175, paid, printed),
% Actions = [print_receipt].

% Query 3: Insufficient balance failure test
% Customer has 40 EGP, tries to buy rice (60) -> payment fails, no receipt printed.
% ?- plan(state([], 0, 40, not_paid, not_printed), [104], FinalState, Actions).
% Expected:
% false.
