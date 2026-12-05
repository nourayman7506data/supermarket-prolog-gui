
% ---------- Payment & Customer Balance ----------
% State format: state(Items, Total, Balance, Payment, Receipt)

% ---------- Update Customer Balance ----------
update_customer_balance(
    state(Items, Total, Balance, not_paid, not_printed),
    state(Items, Total, NewBalance, paid, not_printed)
) :-
    valid_state(state(Items, Total, Balance, not_paid, not_printed)),
    Items \= [],
    Total > 0,
    Balance >= Total,
    NewBalance is Balance - Total.

% ---------- Reference Examples ----------

% 1) Successful payment
example_payment_success(
    state([item(101, milk), item(102, bread)],
          55, 145, paid, not_printed)
).

% 2) Insufficient balance
example_payment_failed(
    state([item(101, milk), item(102, bread)],
          55, 30, not_paid, not_printed)
).

% 3) Balance equals total
example_exact_balance(
    state([item(101, milk)], 35, 0, paid, not_printed)
).

% ---------- Testing ----------

% Test 1: Sufficient Balance
% ?- S = state([item(101, milk)], 35, 200, not_paid, not_printed),
%    update_customer_balance(S, NewS).
% Expected:
% NewS = state([item(101, milk)], 35, 165, paid, not_printed).

% Test 2: Insufficient Balance
% ?- S = state([item(101, milk)], 35, 20, not_paid, not_printed),
%    update_customer_balance(S, NewS).
% Expected: false.

% Test 3: Exact Balance
% ?- S = state([item(101, milk)], 35, 35, not_paid, not_printed),
%    update_customer_balance(S, NewS).
% Expected:
% NewS = state([item(101, milk)], 35, 0, paid, not_printed).

% Test 4: Empty Shopping Cart
% ?- S = state([], 0, 200, not_paid, not_printed),
%    update_customer_balance(S, NewS).
% Expected: false.

