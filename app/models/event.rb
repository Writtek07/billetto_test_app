class Event < ApplicationRecord
  has_one :categorization, dependent: :destroy
  has_one :location, dependent: :destroy

  validates :title, presence: true
  validates :startdate, presence: true
  validates :enddate, presence: true
  validate :enddate_after_startdate

  private

  def enddate_after_startdate
    return if enddate.blank? || startdate.blank?

    if enddate < startdate
      errors.add(:enddate, "must be after the start date")
    end
  end
end
