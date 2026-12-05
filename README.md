<div align="center">

# 🛒 Supermarket Checkout & Prolog Planner

**An interactive Streamlit web interface powered by SWI-Prolog for state-based supermarket checkout planning, payment handling, and receipt generation.**

[![Live Demo](https://img.shields.io/badge/Live%20Demo-Streamlit%20App-FF4B4B?style=for-the-badge&logo=streamlit&logoColor=white)](https://supermarket-prolog-gui-3mbjqkvrobmlcgqh6wpjaq.streamlit.app/)
![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Prolog](https://img.shields.io/badge/Prolog-SWI--Prolog-C8102E?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Deployed-2EA44F?style=for-the-badge)

### 🌐 Live App Link
**[https://supermarket-prolog-gui-3mbjqkvrobmlcgqh6wpjaq.streamlit.app/](https://supermarket-prolog-gui-3mbjqkvrobmlcgqh6wpjaq.streamlit.app/)**

</div>

---

## ✨ Overview

This project bridges a clean **Streamlit** frontend with a **SWI-Prolog** reasoning and planning engine to simulate supermarket checkout operations step by step. Users can build a shopping cart, configure initial customer and state parameters, execute Prolog planning (`plan/4`), and inspect both the resulting state transitions and the final receipt.

---

## 🚀 Key Features

* **Interactive Catalog & Manual ID Entry:** Add products with a single click or enter a product ID/barcode manually (including testing invalid/unknown IDs).
* **Flexible Initial State Modes:** Test both **`New Checkout (not_paid, not_printed)`** and **`Already Paid (paid, not_printed)`** scenarios.
* **Live Prolog Plan Execution:** Communicates with `swipl` via Python `subprocess` to compute `Actions` and `FinalState`.
* **Clear Output & Receipt View:** Displays executed Prolog actions, the final state term, and a formatted supermarket receipt.
* **Cross-Platform Ready:** Automatically detects `swipl` across local Windows setups and Linux cloud containers.

---

## 🗂️ Project Structure

| File | Role |
| :--- | :--- |
| `app.py` | Streamlit GUI and Python-to-SWI-Prolog execution bridge |
| `planning.pl` | Top-level planning predicate (`plan/4`) orchestrating actions and states |
| `actions.pl` | Action definitions, preconditions, and state effects |
| `state.pl` | State structure and state transition helpers |
| `scanning.pl` | Item scanning and catalog lookup predicates |
| `payment.pl` | Payment checks and balance deduction logic |
| `receipt.pl` | Receipt printing action and status transition |
| `goal.pl` | Goal state specifications |
| `requirements.txt` | Python dependencies (`streamlit`) |
| `packages.txt` | System-level dependencies for cloud deployment (`swi-prolog`) |

---

## 💻 Local Setup

1. Make sure **Python** and **SWI-Prolog** are installed on your machine.
2. Install Python requirements:
   ```bash
   pip install -r requirements.txt
   ```
3. Run the application:
   ```bash
   streamlit run app.py
   ```

---

## ☁️ Cloud Deployment

The application is deployed on **Streamlit Community Cloud** and available at:
👉 [https://supermarket-prolog-gui-3mbjqkvrobmlcgqh6wpjaq.streamlit.app/](https://supermarket-prolog-gui-3mbjqkvrobmlcgqh6wpjaq.streamlit.app/)
