import json
import os
import shutil
import subprocess
import streamlit as st

st.set_page_config(page_title="Supermarket Prolog GUI", layout="wide")
st.title("🛒 Supermarket Checkout & Prolog Planner")


def get_swipl():
    win_path = r"C:\Program Files\swipl\bin\swipl.exe"
    if os.path.exists(win_path):
        return win_path
    return shutil.which("swipl")


SWIPL = get_swipl()
PROJECT_DIR = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/")

PRODUCTS = {
    101: ("Milk", 35),
    102: ("Bread", 20),
    103: ("Juice", 25),
    104: ("Rice", 60),
    105: ("Eggs", 90),
    106: ("Cheese", 75),
    107: ("Yogurt", 15),
    108: ("Sugar", 40),
    109: ("Tea", 55),
    110: ("Coffee", 85),
    111: ("Oil", 70),
    112: ("Pasta", 18),
    113: ("Soap", 22),
    114: ("Detergent", 65),
    115: ("Water", 10),
}

if "cart" not in st.session_state:
    st.session_state.cart = []


def run_prolog(query_body: str):
    if not SWIPL:
        return {"ok": False, "err": "SWI-Prolog (swipl) is not installed in this environment."}
    full_query = f"cd('{PROJECT_DIR}'), consult('planning.pl'), {query_body}, halt."
    proc = subprocess.run(
        [SWIPL, "-q", "-g", full_query],
        capture_output=True,
        text=True,
        encoding="utf-8",
        timeout=10,
    )
    for line in proc.stdout.splitlines():
        if line.startswith("RESULT:"):
            return json.loads(line.replace("RESULT:", "", 1))
    return {"ok": False, "err": proc.stderr}


# --- Sidebar: Initial State & Add by ID ---
with st.sidebar:
    st.header("⚙️ Initial State Settings")
    balance = st.number_input("Customer Balance (EGP)", min_value=0, value=200, step=10)
    mode = st.selectbox(
        "Initial State Mode",
        [
            "New Checkout (not_paid, not_printed)",
            "Already Paid (paid, not_printed)",
        ],
    )

    st.divider()
    st.subheader("🔢 Add Item by ID (Barcode)")
    item_id = st.number_input("Enter Product ID", min_value=1, value=101, step=1)
    if st.button("➕ Add by ID", use_container_width=True):
        st.session_state.cart.append(int(item_id))

    if st.button("↩️ Remove Last Item", use_container_width=True):
        if st.session_state.cart:
            st.session_state.cart.pop()
            st.rerun()

    if st.button("🗑️ Clear Cart", use_container_width=True):
        st.session_state.cart = []
        st.rerun()

col1, col2 = st.columns([1.2, 1])

# --- Column 1: Product Catalog & Cart ---
with col1:
    st.subheader("1️⃣ Product Catalog (Click to Scan)")
    cols = st.columns(3)
    for idx, (code, (name, price)) in enumerate(PRODUCTS.items()):
        with cols[idx % 3]:
            if st.button(f"{name}\n#{code} — {price} EGP", key=f"btn_{code}", use_container_width=True):
                st.session_state.cart.append(code)

    st.divider()
    st.subheader("🛒 Current Cart")
    if st.session_state.cart:
        h1, h2, h3, h4 = st.columns([1.2, 3.3, 1.8, 1.2])
        h1.write("**ID**")
        h2.write("**Product**")
        h3.write("**Price (EGP)**")
        h4.write("**Remove**")

        for idx, code in enumerate(st.session_state.cart):
            c1, c2, c3, c4 = st.columns([1.2, 3.3, 1.8, 1.2])
            c1.write(f"#{code}")
            c2.write(PRODUCTS[code][0] if code in PRODUCTS else "❌ UNKNOWN ID")
            c3.write(str(PRODUCTS[code][1]) if code in PRODUCTS else "0")
            if c4.button("❌", key=f"del_{idx}_{code}", help="Remove item"):
                st.session_state.cart.pop(idx)
                st.rerun()

        est_total = sum(PRODUCTS[c][1] for c in st.session_state.cart if c in PRODUCTS)
        st.info(f"**Estimated Total:** {est_total} EGP")
    else:
        st.caption("Cart is empty.")

# --- Column 2: Run Prolog Plan & Receipt ---
with col2:
    st.subheader("2️⃣ Execute Prolog Plan")
    if st.button("▶️ Run Checkout Plan", type="primary", use_container_width=True):
        cart = st.session_state.cart
        if not cart:
            st.warning("Please add at least one item first.")
            st.stop()

        est_total = sum(PRODUCTS[c][1] for c in cart if c in PRODUCTS)
        valid_cart = [c for c in cart if c in PRODUCTS]

        if "Already Paid" in mode:
            items_pl = "[" + ",".join(f"item({c}, {PRODUCTS[c][0].lower()})" for c in valid_cart) + "]"
            s0 = f"state({items_pl}, {est_total}, {int(balance)}, paid, not_printed)"
            b_list = "[]"
        else:
            s0 = f"state([], 0, {int(balance)}, not_paid, not_printed)"
            b_list = "[" + ",".join(map(str, cart)) + "]"

        q = f"""
        S0 = {s0},
        ( plan(S0, {b_list}, FinalState, Actions) ->
            FinalState = state(FItems, FTotal, FBalance, FPayment, FReceipt),
            term_string(FItems, ItemsStr),
            term_string(Actions, ActionsStr),
            format('RESULT:{{"ok":true,"items":~q,"total":~w,"rem":~w,"payment":"~w","receipt":"~w","actions":~q}}~n',
                   [ItemsStr, FTotal, FBalance, FPayment, FReceipt, ActionsStr])
        ;
            writeln('RESULT:{{"ok":false}}')
        )
        """
        res = run_prolog(q)

        if res.get("ok"):
            st.success("✅ Checkout Completed & Receipt Printed!")

            st.write("**Executed Actions (`Actions`):**")
            st.code(res["actions"], language="prolog")

            st.write("**Final State (`FinalState`):**")
            st.code(
                f"state({res['items']}, {res['total']}, {res['rem']}, {res['payment']}, {res['receipt']})",
                language="prolog",
            )

            st.write("**Receipt:**")
            receipt_lines = [
                "====================================",
                "         SUPERMARKET RECEIPT        ",
                "====================================",
            ]
            for c in valid_cart:
                name, price = PRODUCTS[c]
                receipt_lines.append(f"  - {name:<12} : {price} EGP")
            receipt_lines.extend([
                "------------------------------------",
                f"Total     : {res['total']} EGP",
                f"Remaining : {res['rem']} EGP",
                f"Payment   : {res['payment'].upper()}",
                f"Receipt   : {res['receipt'].upper()}",
                "====================================",
            ])
            st.code("\n".join(receipt_lines), language="text")
        else:
            st.error("❌ Plan Failed (Prolog returned false — check balance or item IDs)")
            if res.get("err"):
                st.code(res["err"])