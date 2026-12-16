class Conversations::UnassignmentJob < ApplicationJob
  queue_as :low

  def perform(account:)
    unassignable_conversations = conversation_scope(account).limit(Limits::BULK_ACTIONS_LIMIT)
    unassignable_conversations.each do |conversation|
      attrs = { assignee_id: nil }
      attrs[:team_id] = nil if account.auto_unassign_team
      conversation.update!(attrs)
    end
  end

  private

  def conversation_scope(account)
    base_scope = if account.auto_unassign_ignore_waiting
                   account.conversations.unassignable_not_waiting(account.auto_unassign_after)
                 else
                   account.conversations.unassignable_all(account.auto_unassign_after)
                 end
    base_scope = base_scope.where(inbox_id: account.auto_unassign_inbox_ids) if account.auto_unassign_inbox_ids.present?
    base_scope.where.not(contact_id: nil)
  end
end
