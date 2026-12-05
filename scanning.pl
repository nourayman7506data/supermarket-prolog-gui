% ============================================================
% scanning.pl
% Member 3: Scan Item & Verify Price
%
% Dependencies:
%   actions.pl : product(BarcodeID, Name, Price).
%   state.pl   : state(Items, Total, Balance, Payment, Receipt)
%                and valid_state/1.
%
% Load all files in SWI-Prolog with:
%   ?- [actions, state, scanning].
% ============================================================

% ------------------------------------------------------------
% verify_price(+BarcodeID, +ExpectedPrice)
%
% Succeeds only if:
%   1. The barcode exists in the product database.
%   2. The supplied price matches the registered product price.
%
% Example:
%   ?- verify_price(101, 35).
%   true.
%
%   ?- verify_price(101, 40).
%   false.
%
%   ?- verify_price(999, 10).
%   false.
% ------------------------------------------------------------

verify_price(BarcodeID, ExpectedPrice) :-
    product(BarcodeID, _Name, DatabasePrice),
    number(ExpectedPrice),
    ExpectedPrice =:= DatabasePrice.


% ------------------------------------------------------------
% scan_item(+BarcodeID, +CurrentState, -NewState)
%
% Scans one product and returns an updated checkout state.
%
% The product is added as item(BarcodeID, Name), and its price
% is added to Total. Balance, Payment, and Receipt stay unchanged.
%
% Scanning is allowed only before payment and before printing.
% If the barcode does not exist, or the state is invalid, this
% predicate fails without producing a new state.
% ------------------------------------------------------------

scan_item(BarcodeID,
          state(Items, Total, Balance, not_paid, not_printed),
          state(NewItems, NewTotal, Balance, not_paid, not_printed)) :-

    % Make sure the current state follows the agreed structure.
    valid_state(state(Items, Total, Balance, not_paid, not_printed)),

    % Find the product and its registered price.
    product(BarcodeID, Name, Price),

    % Verify that the price being used matches the database.
    verify_price(BarcodeID, Price),

    % Add the scanned product to the cart.
    append(Items, [item(BarcodeID, Name)], NewItems),

    % Update the total price.
    NewTotal is Total + Price.


% ------------------------------------------------------------
% Sample test queries
% ------------------------------------------------------------

% Test 1: Scan milk (barcode 101, price 35).
% Expected:
% state([item(101,milk)], 35, 200, not_paid, not_printed)
%
% ?- initial_state(S), scan_item(101, S, NewS).

% Test 2: Scan bread after milk.
% Expected:
% state([item(101,milk),item(102,bread)], 55, 200,
%       not_paid, not_printed)
%
% ?- initial_state(S),
%    scan_item(101, S, S1),
%    scan_item(102, S1, S2).

% Test 3: Try to scan an unknown barcode.
% Expected: false.
%
% ?- initial_state(S), scan_item(999, S, _).

% Test 4: Verify a correct and an incorrect price.
% ?- verify_price(101, 35).   % true
% ?- verify_price(101, 40).   % false


% ------------------------------------------------------------
% verify_price(+BarcodeID, +CurrentState, -NewState)
%
% State transition form of the price check. It succeeds only if
% the state is valid and the product has a correct price.
% Checking a price does not change the state.
%
% ?- initial_state(S), verify_price(101, S, NewS).
% ------------------------------------------------------------

verify_price(BarcodeID, State, State) :-
    valid_state(State),
    product(BarcodeID, _Name, Price),
    verify_price(BarcodeID, Price).
