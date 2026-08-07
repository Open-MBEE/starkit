library package Starkit_AlgoDomain {
  private import ScalarValues::*;
  private import ISQ::*;
  private import SI::*;
  attribute def Orbit {
    attribute semiMajorAxis :> ISQBase::length = 7000 [kilometre];
    attribute eccentricity : Real = 0.01;
    attribute inclination : Real = 28.5 [degree] {
      assert constraint { that >= 0 and that <= 90 }
    }
    attribute RAAN : Real = 0 [degree];
    attribute argumentOfPeriapsis : Real = 0 [degree];
    attribute trueAnomaly : Real = 0 [degree];
  }
  attribute def PlanetModel {
    attribute planet_albedo : Real;
    attribute planet_emissivity : Real;
    attribute planet_temperature :> ISQBase::thermodynamicTemperature = 0 [
      kelvin
    ];
    attribute solar_constant : Real;
  }
  attribute def Shadows {
    attribute prenumbra_entry : Real;
    attribute prenumbra_exit : Real;
    attribute numbra_entry : Real;
    attribute numbra_exit : Real;
    assert constraint { prenumbra_entry < numbra_entry }
  }
}
library package Starkit {
  private import ScalarValues::*;
  private import ISQ::*;
  private import SI::*;
  private import Starkit_AlgoDomain::*;
  private import NumericalFunctions::*;
  port def ServiceConnectionPoint;
  port def N2N;
  part def Solari {
    port scp : ServiceConnectionPoint;
    attribute uid;
    attribute typeID;
    attribute mass : ISQBase::MassValue default 0 [kg];
  }
  part def Nexus {
    ref part solari : Solari [0..*];
    port scp_inside1 : ServiceConnectionPoint;
    port scp_inside2 : ServiceConnectionPoint;
    port scp_inside3 : ServiceConnectionPoint;
    port scp_inside4 : ServiceConnectionPoint;
    port scp_inside5 : ServiceConnectionPoint;
    port scp_inside6 : ServiceConnectionPoint;
    port scp_inside7 : ServiceConnectionPoint;
    port scp_outside1 : ServiceConnectionPoint;
    port scp_outside2 : ServiceConnectionPoint;
    port scp_outside3 : ServiceConnectionPoint;
    port scp_outside4 : ServiceConnectionPoint;
    port scp_outside5 : ServiceConnectionPoint;
    port scp_outside6 : ServiceConnectionPoint;
    port scp_outside7 : ServiceConnectionPoint;
    port bottom : N2N;
    port top : N2N;
    attribute uid;
    attribute mass : ISQBase::MassValue default 50 [kg];
  }
  part def Molecule {
    attribute uid;
    attribute fuelMass : ISQBase::MassValue;
    part nexus : Nexus [0..*];
    part solari : Solari [0..*];
    attribute totalMass : ISQBase::MassValue = sum(nexus.mass) + sum(solari.mass);
  }
  part def PowerUnit :> Solari { attribute :>> Solari::typeID = 0; attribute :>> Solari::mass = 10 [kg]; }
  part def ThrusterSolari :> Solari;
  part def HIPARC :> ThrusterSolari { attribute :>> Solari::typeID = 14; attribute :>> Solari::mass = 10 [kg]; }
  part def BHT40 :> ThrusterSolari { attribute :>> Solari::typeID = 15; attribute :>> Solari::mass = 10 [kg];}
  part def Battery :> Solari { attribute :>> Solari::typeID = 1; attribute :>> Solari::mass = 10 [kg];}
  part def ThermalUnit :> Solari { attribute :>> Solari::typeID = 2; attribute :>> Solari::mass = 10 [kg];}
  part def Communication :> Solari { attribute :>> Solari::typeID = 4; attribute :>> Solari::mass = 10 [kg];}
  part def Attitude :> Solari { attribute :>> Solari::typeID = 3; attribute :>> Solari::mass = 10 [kg];}
  part def PayloadInside :> Solari { attribute :>> Solari::typeID = 9; attribute :>> Solari::mass = 10 [kg];}
  part def PayloadOutside :> Solari { attribute :>> Solari::typeID = 10; attribute :>> Solari::mass = 10 [kg];}
  part def FuelTankInside :> Solari { attribute :>> Solari::typeID = 16; attribute :>> Solari::mass = 10 [kg];}
  part def FuelTankOutside :> Solari { attribute :>> Solari::typeID = 17; attribute :>> Solari::mass = 10 [kg];}
  part def Compute :> Solari { attribute :>> Solari::typeID = 5; attribute :>> Solari::mass = 10 [kg];}
  part def Transporter :> Solari { attribute :>> Solari::typeID = 6; attribute :>> Solari::mass = 10 [kg];}
  part def TripleRadiator :> Solari { attribute :>> Solari::typeID = 11; attribute :>> Solari::mass = 10 [kg];}
  part def ElectronicBox;
  part def HeatExchanger;
  part def Radiator;
  action def add_nexus {
    in part mIn : Molecule;
    in part nIn : Nexus;
    out part mOut : Molecule;
  }
  action def add_solari {
    in part mIn : Molecule;
    in part nIn : Nexus;
    in part sIn : Solari;
    in attribute pos : Integer;
    out part mOut : Molecule;
  }
  action def move_solari {
    in part mIn : Molecule;
    in part sIn : Solari;
    in part destNexus : Nexus;
    in attribute destPos : Integer;
    out part mOut : Molecule;
  }
  action def calculate_total_mass {
    in part mIn : Molecule;
    out attribute total_mass : ISQBase::MassValue;
  }
  action def calculate_total_power {
    in part mIn : Molecule;
    out attribute total_mass : ISQMechanics::PowerValue;
  }
  action def change_radiator_angle {
    in part mIn : Molecule;
    in part thIn : ThermalUnit;
    in attribute deploy_angle : Real = 0 [degree];
    in attribute rot_angle : Real = 0 [degree];
  }
}
package Molecule_1N {
  private import Starkit::*;
  part M0001_1N : Molecule {
    attribute :>> Molecule::uid = "M0001_1N";
    part nx007 : Nexus :> Molecule::nexus {
      attribute :>> Nexus::uid = "NX007";
    }
    part pwr001 : PowerUnit :> Molecule::solari;
  }
}
package MoleculeAnalsyis {
  private import ISQ::*;
  private import SI::*;
  private import Starkit::*;
  private import Molecule_1N::*;
  requirement def MaxFuelMassRequirement {
    attribute actualFuelMass : ISQBase::MassValue;
    attribute requiredMaxFuelMass : ISQBase::MassValue;
    require constraint { actualFuelMass <= requiredMaxFuelMass }
  }
  analysis def FuelMassAnalysis {
    subject molecule : Molecule;
    in attribute startAltitude;
    in attribute targetAltitude;
    in requirement fuelMassRequirement : MaxFuelMassRequirement;
    return out calculatedFuelMass : ISQBase::MassValue;
    objective fuelMassAnalysisObjective {
      doc
      /* The objective of this analysis is to determine whether the
       * current molecule design configuration can satisfy the fuel
       * mass requirement.
       */
      require FuelMassAnalysis::fuelMassRequirement {
        :>> MaxFuelMassRequirement::actualFuelMass = calculatedFuelMass;
      }
    }
    action calculateOrbitTransfer {
      in molecule : Molecule = M0001_1N;
      in startAlt :> ISQSpaceTime::distance = startAltitude [kilometre];
      in targetAlt :> ISQSpaceTime::distance = targetAltitude [kilometre];
      out fuelMass : ISQBase::MassValue = calculatedFuelMass [kilogram];
    }
  }
  requirement maxrequiredMaxFuelMass : MaxFuelMassRequirement {
    attribute
      :>> MaxFuelMassRequirement::requiredMaxFuelMass : ISQBase::MassValue =
      0.25 [kilogram];
  }
  part analysisContext {
    analysis fuelMassAnalysis : FuelMassAnalysis {
      subject :>> FuelMassAnalysis::molecule :> M0001_1N;
      in attribute startAltitude = 250 [kilometre];
      in attribute targetAltitude = 300 [kilometre];
      in requirement fuelMassRequirement = maxrequiredMaxFuelMass;
    }
    part mymolecule_analyzed :> M0001_1N {
      attribute :>> Molecule::fuelMass = fuelMassAnalysis.calculatedFuelMass;
    }
    assert satisfy maxrequiredMaxFuelMass by mymolecule_analyzed;
  }
}