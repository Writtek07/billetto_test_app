class ApplicationSubscriptions
  def self.handlers
    top_level_subscriptions
      .merge(Voting.subscriptions)
  end

  def self.top_level_subscriptions
    Subscriptions.new
  end
end
