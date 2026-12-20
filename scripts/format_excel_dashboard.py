from pathlib import Path

from openpyxl import load_workbook
from openpyxl.styles import Font, PatternFill, Alignment
from openpyxl.chart import BarChart, LineChart, PieChart, Reference
from openpyxl.formatting.rule import CellIsRule
from openpyxl.utils import get_column_letter

FILE = (
    Path(__file__).resolve().parent.parent
    / "reports" / "banking_dashboard.xlsx"
)

wb = load_workbook(FILE)

NAVY = "17365D"
BLUE = "2563EB"
WHITE = "FFFFFF"
GREEN = "DCFCE7"
RED = "FEE2E2"
LIGHT = "F1F5F9"

# 1. Format worksheets
if "Dashboard" in wb.sheetnames:
    del wb["Dashboard"]

for ws in wb.worksheets:

    ws.freeze_panes = "A2"
    ws.auto_filter.ref = ws.dimensions
    ws.sheet_view.showGridLines = False
    ws.row_dimensions[1].height = 30

    for cell in ws[1]:
        cell.fill = PatternFill("solid", fgColor=NAVY)
        cell.font = Font(color=WHITE, bold=True)
        cell.alignment = Alignment(horizontal="center")

    for column in ws.columns:
        header = str(column[0].value or "")
        max_length = max(
            len(str(cell.value or "")) for cell in column
        )

        ws.column_dimensions[column[0].column_letter].width = (
            min(max(max_length + 3, 15), 45)
        )

        for cell in column[1:]:
            if cell.row % 2 == 0:
                cell.fill = PatternFill("solid", fgColor=LIGHT)

            if isinstance(cell.value, (int, float)):
                if "rate" in header or "pct" in header:
                    cell.number_format = '0.00"%"'
                elif "uzs" in header or "amount" in header:
                    cell.number_format = "#,##0.00"
                else:
                    cell.number_format = "#,##0"

        if header == "status" and ws.max_row > 1:
            letter = column[0].column_letter
            cell_range = f"{letter}2:{letter}{ws.max_row}"

            for status, color in [("PASS", GREEN), ("FAIL", RED)]:
                ws.conditional_formatting.add(
                    cell_range,
                    CellIsRule(
                        operator="equal",
                        formula=[f'"{status}"'],
                        fill=PatternFill("solid", fgColor=color)
                    )
                )

# 2. Create Dashboard
dash = wb.create_sheet("Dashboard", 0)
dash.sheet_view.showGridLines = False

for col in range(1, 17):
    dash.column_dimensions[get_column_letter(col)].width = 12

dash.merge_cells("A1:P2")
dash["A1"] = "BANKING ANALYTICS DASHBOARD"
dash["A1"].font = Font(size=24, bold=True, color=WHITE)
dash["A1"].fill = PatternFill("solid", fgColor=NAVY)
dash["A1"].alignment = Alignment(
    horizontal="center", vertical="center"
)

dash.merge_cells("A3:P3")
dash["A3"] = "19.12.2025 - 18.12.2026 | Synthetic Banking Data"
dash["A3"].alignment = Alignment(horizontal="center")
dash["A3"].font = Font(color="64748B", italic=True)

# 3. KPI Cards
def kpi_card(start_col, end_col, label, formula, fmt):
    dash.merge_cells(
        start_row=5, start_column=start_col,
        end_row=5, end_column=end_col
    )
    dash.merge_cells(
        start_row=6, start_column=start_col,
        end_row=7, end_column=end_col
    )

    title = dash.cell(5, start_col, label)
    value = dash.cell(6, start_col, formula)

    title.font = Font(bold=True, color=WHITE, size=12)
    title.fill = PatternFill("solid", fgColor=NAVY)

    value.font = Font(bold=True, color=BLUE, size=22)
    value.fill = PatternFill("solid", fgColor=LIGHT)
    value.number_format = fmt

    for cell in [title, value]:
        cell.alignment = Alignment(
            horizontal="center", vertical="center"
        )


kpi_card(1, 4, "TOTAL TRANSACTIONS",
         "=KPIs!A2", "#,##0")

kpi_card(5, 8, "TURNOVER (UZS)",
         "=KPIs!H2", "#,##0")

kpi_card(9, 12, "CUSTOMERS",
         "=KPIs!B2", "#,##0")

kpi_card(13, 16, "SUCCESS RATE",
         "=KPIs!G2/100", "0.00%")

# 4. Chart helper
def add_chart(chart, sheet, category_col,
              value_col, title, position):

    ws = wb[sheet]

    data = Reference(
        ws, min_col=value_col,
        min_row=1, max_row=ws.max_row
    )

    categories = Reference(
        ws, min_col=category_col,
        min_row=2, max_row=ws.max_row
    )

    chart.add_data(data, titles_from_data=True)
    chart.set_categories(categories)
    chart.title = title
    chart.width = 16
    chart.height = 9

    dash.add_chart(chart, position)


# 5. Visualizations
add_chart(
    LineChart(), "Monthly", 1, 5,
    "Monthly Turnover (UZS)", "A10"
)

add_chart(
    BarChart(), "Transaction Types", 1, 4,
    "Turnover by Transaction Type", "I10"
)

add_chart(
    PieChart(), "Customers", 1, 2,
    "Customer Segmentation", "A29"
)

add_chart(
    BarChart(), "Geography", 1, 4,
    "Turnover by Country", "I29"
)

# 6. Transaction Status Distribution
dash["A49"] = "Transaction Status"
dash["B49"] = "Count"

dash["A50"] = "Completed"
dash["B50"] = "=KPIs!D2"

dash["A51"] = "Failed"
dash["B51"] = "=KPIs!E2"

dash["A52"] = "Pending"
dash["B52"] = "=KPIs!F2"

status_chart = PieChart()
status_chart.title = "Transaction Status Distribution"
status_chart.add_data(
    Reference(dash, min_col=2, min_row=49, max_row=52),
    titles_from_data=True
)
status_chart.set_categories(
    Reference(dash, min_col=1, min_row=50, max_row=52)
)
status_chart.width = 16
status_chart.height = 9

dash.add_chart(status_chart, "A55")

# 7. Save
wb.active = 0
wb.save(FILE)

print("Excel Dashboard formatted successfully!")
print(f"File: {FILE}")