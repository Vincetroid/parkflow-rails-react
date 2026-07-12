require "rails_helper"

RSpec.describe Vehicle, type: :model do
  describe "normalización de placa" do
    it "limpia espacios y pone mayúsculas antes de guardar" do
      vehicle = create(:vehicle, license_plate: "  abc-123 ")

      expect(vehicle.license_plate).to eq("ABC-123")
    end

    it "también normaliza al consultar (find_by encuentra la variante)" do
      create(:vehicle, license_plate: "ABC-123")

      expect(Vehicle.find_by(license_plate: " abc-123 ")).to be_present
    end
  end

  describe "unicidad" do
    it "rechaza placas duplicadas aunque cambie el formato" do
      create(:vehicle, license_plate: "ABC-123")

      duplicate = build(:vehicle, license_plate: "abc-123")

      expect(duplicate).not_to be_valid
    end
  end
end
