
/*
  Unified State Structure:
  state(Items, Total, Balance, Payment, Receipt)    ?? ???? ????? ???? ??????? ??????

  Field Specifications (Contract for all team members):
  - Items   : List of scanned items formatted as item(BarcodeID, Name)
              Example: [item(101, milk), item(102, bread)]
  - Total   : Number >= 0 (Total price of scanned items)
  - Balance : Number >= 0 (Customer's available balance)
  - Payment : Atom -> strictly 'not_paid' or 'paid'
  - Receipt : Atom -> strictly 'not_printed' or 'printed'
*/

% ---------- Initial State ----------
% Starts with an empty cart, 0 total, 200 EGP balance, unpaid, and unprinted.
initial_state(state([], 0, 200, not_paid, not_printed)).

% ---------- State Structure Validation ----------
% Helper predicate to verify that any state follows the agreed format.
valid_state(state(Items, Total, Balance, Payment, Receipt)) :-
    is_list(Items),
    number(Total), Total >= 0,
    number(Balance), Balance >= 0,
    member(Payment, [not_paid, paid]),
    member(Receipt, [not_printed, printed]).

% ---------- Reference Examples (For Team & Testing) ----------
% 1) Initial state before scanning any items
example_initial(state([], 0, 200, not_paid, not_printed)).

% 2) Mid-checkout state after scanning milk (35) and bread (20)
example_scanned(state([item(101, milk), item(102, bread)], 55, 200, not_paid, not_printed)).

% 3) Final completed state after payment and receipt printing
example_completed(state([item(101, milk), item(102, bread)], 55, 145, paid, printed)).
