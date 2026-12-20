# Member Access Lattice

An interactive Database Security Lab project that shows every possible group of 1–9 members and the permissions each group shares on a single resource.

The app runs offline in a browser. It simulates permissions for study and does not enforce access to real files or databases.

## Quick start

1. Download or clone the project. If you downloaded a ZIP, extract it first.
2. Keep the four application files together and open `index.html` in a modern browser.
3. Choose a member count, then enter each person's name and position.
4. Check **Read** and **Write** for each position. Members with the same position share those settings.
5. Select a node to see the members, their positions, individual permissions and shared access. You can also use Tab, then Enter or Space.

Use **Zoom** and scroll inside the diagram to explore larger groups. Reloading the page restores the sample data. No server, database, package installation or internet connection is required.

## Try the default example

| ID | Name | Position | Read | Write |
| --- | --- | --- | :---: | :---: |
| U01 | Mahesh | Manager | Yes | Yes |
| U02 | Asha | Reviewer | Yes | No |
| U03 | Ravi | Contributor | No | Yes |

Select **U01 U02**. Both members can read, but only Mahesh can write, so the node shows **Read only**. Check **Write** for Reviewer. The same node now shows **Read + Write**.

Increase the member count from 3 to 4. The diagram expands from 8 to 16 nodes. The fourth sample member, Neha, has the Guest position and starts with no access.

## Reading the lattice

Each node represents a subset of members. The empty set (∅) is at the bottom and the full group is at the top. Each line connects groups that differ by exactly one member. Moving upward adds a member and can reduce the permissions shared by everyone.

For **n** members, the diagram contains **2ⁿ nodes** across **n + 1 levels**. The app limits the input to 9 members because each additional member doubles the node count.

### How permissions work

Position names ignore case and surrounding spaces. New positions start with no permissions. A blank position appears as **Unassigned** and has no access until you enter a position.

| Colour | Access | Binary mask |
| --- | --- | --- |
| Grey | No access | `00` |
| Green | Read only | `01` |
| Orange | Write only | `10` |
| Purple | Read + Write | `11` |

The `shared()` function uses bitwise AND to keep only permissions held by every member. For example, `11 & 01 = 01` in binary. The app assigns the empty set no access by convention.

## Project files

| File | Responsibility |
| --- | --- |
| [index.html](index.html) | Defines the controls, permission table, details panel and SVG drawing area. |
| [style.css](style.css) | Styles the responsive layout, controls and selected nodes. |
| [script.js](script.js) | Generates subsets, draws the interactive SVG lattice and updates shared permissions. |
| [permissions.svg](permissions.svg) | Displays the static colour legend below the diagram. |

## Quick checks

- With the original sample settings, select **U02 U03**. The expected result is **No access** because the two members have no permission in common.
- Give two members the same position. Changing that position's permissions should update both members.
- Choose 9 members. The count should show **512 nodes · 10 levels**.
