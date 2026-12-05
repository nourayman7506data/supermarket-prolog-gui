# Supermarket Checkout & Prolog Planner (Streamlit GUI)

An interactive web application built with **Streamlit** and **SWI-Prolog** to simulate supermarket checkout flows, state transitions, action planning, and receipt generation.

## Overview

The application provides a visual interface on top of a Prolog knowledge base and planner to demonstrate how states evolve during a checkout session—covering item scanning, payment handling, balance updates, and receipt printing across both `New Checkout (not_paid, not_printed)` and `Already Paid (paid, not_printed)` modes.

## Key Features

- **Interactive Product Catalog:** Add products by clicking catalog buttons or entering a product ID / barcode manually (including testing unknown IDs).
- **Initial State Configuration:** Configure customer balance (EGP) and select the starting state mode (`New Checkout` or `Already Paid`).
- **Prolog Plan Execution:** Invokes `swipl` via Python `subprocess` to evaluate `plan/4` and return the executed `Actions` and `FinalState`.
- **Receipt & State Inspection:** Displays executed Prolog actions, the resulting `FinalState` term, and a formatted supermarket receipt.
- **Cross-Platform SWI-Prolog Detection:** Automatically detects `swipl` on Windows or Linux/cloud environments.

## Project Structure

- `app.py` — Streamlit user interface and Python-to-Prolog execution bridge.
- `planning.pl` — Main planning logic (`plan/4`) coordinating states and actions.
- `actions.pl` — Action definitions and preconditions/effects.
- `state.pl` — State representation and state transition predicates.
- `scanning.pl` — Item scanning and product lookup predicates.
- `payment.pl` — Payment validation and balance update logic.
- `receipt.pl` — Receipt printing state logic.
- `goal.pl` — Goal state conditions.
- `requirements.txt` — Python dependencies (`streamlit`).
- `packages.txt` — System packages required on Linux/cloud deployment (`swi-prolog`).

## Running Locally

1. Install **SWI-Prolog** and **Python**.
2. Install Python dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Run the Streamlit app:
   ```bash
   streamlit run app.py
   ```

## Deployment (Streamlit Community Cloud)

1. Push `app.py`, `requirements.txt`, `packages.txt`, and the `.pl` source files to the root of a public GitHub repository.
2. Connect the repository on [Streamlit Community Cloud](https://share.streamlit.io) with `app.py` as the main file path and deploy.
