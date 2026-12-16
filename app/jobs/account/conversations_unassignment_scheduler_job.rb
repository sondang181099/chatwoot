class Account::ConversationsUnassignmentSchedulerJob < ApplicationJob
  queue_as :scheduled_jobs

  def perform
    Account.with_auto_unassign.find_each(batch_size: 100) do |account|
      Conversations::UnassignmentJob.perform_later(account: account)
    end
  end
end
Account::ConversationsUnassignmentSchedulerJob.prepend_mod_with('Account::ConversationsUnassignmentSchedulerJob')
