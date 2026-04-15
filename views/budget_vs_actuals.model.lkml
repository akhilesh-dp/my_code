connection: "bigquery_connection"

# Include relevant view files
include: "/views/*.view.lkml"

explore: budget_vs_actuals {
  from: gl_balances
  label: "Budget vs. Actuals"
  description: "Compare actual spending and revenue against defined budgets to analyze variance and financial performance."
  tags: ["finance"]

  join: gl_code_combinations {
    # Each balance record corresponds to one specific account combination.
    type: left_outer
    relationship: many_to_one
    sql_on: ${gl_balances.code_combination_id} = ${gl_code_combinations.code_combination_id} ;;
  }

  join: gl_ledgers {
    # Each balance record belongs to a single ledger.
    type: left_outer
    relationship: many_to_one
    sql_on: ${gl_balances.ledger_id} = ${gl_ledgers.ledger_id} ;;
  }

  join: gl_budget_versions {
    # Each budget balance record is associated with a specific budget version.
    type: left_outer
    relationship: many_to_one
    sql_on: ${gl_balances.budget_version_id} = ${gl_budget_versions.budget_version_id} ;;
  }
}