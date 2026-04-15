connection: "bigquery_connection"

# Include relevant view files
include: "/views/*.view.lkml"

explore: journal_audit {
  label: "Journal Audit"
  description: "Provides a detailed, line-level view of all financial transactions for auditing, reconciliation, and deep-dive investigation."
  from: gl_je_lines
  tags: ["finance"]

  join: gl_je_headers {
    # Multiple journal lines make up a single journal header.
    type: left_outer
    relationship: many_to_one
    sql_on: ${gl_je_lines.je_header_id} = ${gl_je_headers.je_header_id} ;;
  }

  join: gl_je_batches {
    # Each journal header belongs to one journal batch.
    type: left_outer
    relationship: many_to_one
    sql_on: ${gl_je_headers.je_batch_id} = ${gl_je_batches.je_batch_id} ;;
  }

  join: gl_code_combinations {
    # Each journal line posts to a single account combination.
    type: left_outer
    relationship: many_to_one
    sql_on: ${gl_je_lines.code_combination_id} = ${gl_code_combinations.code_combination_id} ;;
  }
}