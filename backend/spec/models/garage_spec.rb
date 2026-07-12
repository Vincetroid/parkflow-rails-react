require "rails_helper"

RSpec.describe Garage, type: :model do
  describe "#occupancy" do
    it "cuenta solo las sesiones activas" do
      garage = create(:garage)
      create_list(:parking_session, 2, garage: garage)
      create(:parking_session, :completed, garage: garage)

      expect(garage.occupancy).to eq(2)
    end
  end

  describe "#full?" do
    it "es true justo al llegar a la capacidad" do
      garage = create(:garage, capacity: 1)
      create(:parking_session, garage: garage)

      expect(garage).to be_full
    end
  end

  describe "validaciones" do
    it "exige capacidad positiva" do
      expect(build(:garage, capacity: 0)).not_to be_valid
    end
  end
end
