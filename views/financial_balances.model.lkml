connection: "bigquery_connection"

# Include all view files from the /views/ directory
include: "/views/*.view.lkml"

explore: financial_balances {
  label: "Financial Balances"
  description: "Analyze account balances to report on the current financial health of the organization. The central point for P&L and Balance Sheet reporting."
  tags: ["finance"]

  # Business Reason: Each balance record corresponds to one specific account combination.
  join: gl_code_combinations {
    type: left_outer
    relationship: many_to_one
    sql_on: ${gl_balances.code_combination_id} = ${gl_code_combinations.code_combination_id} ;;
  }

  # Business Reason: Each balance record belongs to a single ledger.
  join: gl_ledgers {
    type: left_outer
    relationship: many_to_one
    sql_on: ${gl_balances.ledger_id} = ${gl_ledgers.ledger_id} ;;
  }

  # Business Reason: Each balance record corresponds to a fiscal period with a specific status (e.g., Open, Closed).
  join: gl_period_statuses {
    type: left_outer
    relationship: many_to_one
    sql_on: ${gl_balances.period_name} = ${gl_period_statuses.period_name} ;;
  }
}