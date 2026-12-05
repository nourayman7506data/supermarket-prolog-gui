%============================================================
% receipt.pl
% Member 5: Print Receipt
%
% Dependencies:
%   actions.pl  : product(BarcodeID, Name, Price).
%   state.pl    : state(Items, Total, Balance, Payment, Receipt)
%                 and valid_state/1.
%
% Load all files in SWI-Prolog with:
%   ?- [actions, state, scanning, receipt].
% ============================================================
% print_items(+Items)
% Prints each scanned item along with its price from actions.pl.
% ------------------------------------------------------------

print_items([]).
print_items([item(BarcodeID, Name) | Rest]) :-
    product(BarcodeID, Name, Price),
    format('  - ~w : ~w EGP~n', [Name, Price]),
    print_items(Rest).

print_current_datetime :-
    get_time(Stamp),
    format_time(string(DateTime), '%Y-%m-%d %H:%M:%S', Stamp),
    format('Date    : ~w~n', [DateTime]).
% ------------------------------------------------------------
% print_receipt(+CurrentState, -NewState)
%
% Prints the receipt and updates Receipt status from
% 'not_printed' to 'printed'.
%
% Succeeds only if:
%   1. CurrentState is valid.
%   2. Payment is 'paid' and Receipt is 'not_printed'.
%   3. Items list is not empty.
% ------------------------------------------------------------

print_receipt(state(Items, Total, Balance, paid, not_printed),
              state(Items, Total, Balance, paid, printed)) :-

% 1. Validate state structure and value domains
valid_state(state(Items, Total, Balance, paid, not_printed)),

% 2. Ensure there is at least one scanned item
Items \= [],

% 3. Print formatted receipt
nl,
writeln('===================================='),
writeln('         SUPERMARKET RECEIPT        '),
print_current_datetime,
writeln('===================================='),
print_items(Items),
writeln('------------------------------------'),
format('Total   : ~w EGP~n', [Total]),
writeln('Payment : PAID'),
writeln('Receipt : PRINTED'),
writeln('===================================='),
writeln('      Thank you for shopping!       '),
writeln('===================================='),
nl.
% ------------------------------------------------------------
%% Sample Test Queries (Success & Failure Cases)
% ------------------------------------------------------------
% Test 1 (Success): Print receipt after successful payment.
% Expected: Prints the receipt with items, total, date/time,
%           and returns NewS with Receipt = 'printed'.
% ?- S = state([item(101, milk), item(102, bread)], 55, 145, paid, not_printed),
%    print_receipt(S, NewS).

% Test 2 (Failure - Not Paid): Attempt to print before payment.
% Expected: false (fails and prints nothing).
%?- example_scanned(S), print_receipt(S, _).

% Test 3 (Failure - Already Printed): Attempt to print an already printed receipt.
% Expected: false.
%?- example_completed(S), print_receipt(S, _).

% Test 4 (Failure - Empty Cart): Attempt to print with no scanned items.
% Expected: false.
%?- print_receipt(state([], 0, 200, paid, not_printed), _).
