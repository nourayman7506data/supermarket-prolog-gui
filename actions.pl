% ---------- Product Database ----------
% Format: product(BarcodeID, Name, Price)
product(101, milk, 35).
product(102, bread, 20).
product(103, juice, 25).
product(104, rice, 60).
product(105, eggs, 90).
product(106, cheese, 75).
product(107, yogurt, 15).
product(108, sugar, 40).
product(109, tea, 55).
product(110, coffee, 85).
product(111, oil, 70).
product(112, pasta, 18).
product(113, soap, 22).
product(114, detergent, 65).
product(115, water, 10).


% ---------- Supported Actions ----------
% Actual implementations are written by Members 3, 4 and 5.
supported_action(scan_item).                % Add scanned product to state and update total
supported_action(verify_price).             % Validate product existence and price in DB
supported_action(update_customer_balance).  % Check balance, deduct total, and mark paid
supported_action(print_receipt).            % Display receipt and mark as printed


% ---------- Action Representation ----------
% action(Name, StateBefore, StateAfter)
% State format: state(Items, Total, Balance, Payment, Receipt)
% Each action delegates to the teammates' implementations.

action(scan_item(ID), S0, S1) :- scan_item(ID, S0, S1).
action(verify_price(ID), S0, S1) :- verify_price(ID, S0, S1).
action(update_customer_balance, S0, S1) :- update_customer_balance(S0, S1).
action(print_receipt, S0, S1) :- print_receipt(S0, S1).


% ---------- Sample Test Queries (load all team files first) ----------
% Load: ?- [actions, state, scanning, payment, receipt].

% Test 1: Scan milk.
% ?- initial_state(S0), action(scan_item(101), S0, S1).
% Expected:
% S1 = state([item(101, milk)], 35, 200, not_paid, not_printed).

% Test 2: Pay after scanning.
% ?- initial_state(S0), action(scan_item(101), S0, S1), action(update_customer_balance, S1, S2).
% Expected:
% S2 = state([item(101, milk)], 35, 165, paid, not_printed).

% Test 3: Print receipt before payment
% ?- initial_state(S0), action(scan_item(101), S0, S1), action(print_receipt, S1, S2).
% Expected: false.

% Test 4: Full flow (scan, pay, print).
% ?- initial_state(S0), action(scan_item(101), S0, S1), action(update_customer_balance, S1, S2), action(print_receipt, S2, S3).
% Expected: the receipt is printed, then
% S3 = state([item(101, milk)], 35, 165, paid, printed).
