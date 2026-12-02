within OpenIPSL.Tests.Controls.PSSE.Relays;
model TestFRQTPATLogic "Unit test verifying single- and multi-stage FRQTPAT timing, reset, latching, and over/under-frequency logic"
  extends Modelica.Icons.Example;

  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60.0)
    "System base power and nominal frequency"
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));

  Modelica.Units.SI.Frequency fDipShort "Under-frequency dip shorter than TP (0.15 s < 0.20 s)";
  Modelica.Units.SI.Frequency fDipLatch "Under-frequency dip exceeding TP and recovering during TB";
  Modelica.Units.SI.Frequency fOverFreq "Over-frequency excursion exceeding FU = 62.0 Hz";
  Modelica.Units.SI.Frequency fDeepDip "Deep under-frequency dip for instantaneous pickup/trip tests";
  Modelica.Units.SI.Frequency fTwoDips "Two consecutive 0.15 s under-frequency dips separated by recovery";
  Modelica.Units.SI.Frequency fMultiStage "Under-frequency dip to 56.5 Hz testing 4-stage user settings";

  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT ufRideThrough(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.20}, TB={0.05})
    "Case 1: Ride-through reset when dip < TP"
    annotation (Placement(transformation(extent={{-20,76},{0,96}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT ufTripLatched(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.20}, TB={0.05})
    "Case 2: Latched trip when frequency recovers during TB"
    annotation (Placement(transformation(extent={{-20,48},{0,68}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT ofTrip(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.20}, TB={0.01})
    "Case 3: Over-frequency trip above 62.0 Hz"
    annotation (Placement(transformation(extent={{-20,20},{0,40}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT instPickup(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.0}, TB={0.05})
    "Case 4: Instantaneous pickup (TP = 0, TB = 0.05 s)"
    annotation (Placement(transformation(extent={{-20,-8},{0,12}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT instTrip(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.0}, TB={0.0})
    "Case 5: Instantaneous trip (TP = 0, TB = 0)"
    annotation (Placement(transformation(extent={{-20,-36},{0,-16}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT nonCumulative(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.20}, TB={0.05})
    "Case 6: Non-cumulative timer reset across two 0.15 s dips"
    annotation (Placement(transformation(extent={{-20,-64},{0,-44}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT multiStage(
    useFrequencyInput=true,
    FL={58.500, 57.000, 57.000, 0.000},
    FU={60.500, 62.000, 62.000, 100.000},
    TP={300.00, 300.00, 0.20000, 0.20000},
    TB={0.01000, 0.01000, 0.01000, 0.01000})
    "Case 7: Single 4-stage FRQTPAT relay with Busno10..Busno13 settings"
    annotation (Placement(transformation(extent={{-20,-92},{0,-72}})));

equation
  fDipShort   = if time >= 1.0 and time < 1.15 then 56.5 else 60.0;
  fDipLatch   = if time >= 1.0 and time < 1.22 then 56.5 else 60.0;
  fOverFreq   = if time >= 1.0 and time < 1.50 then 62.5 else 60.0;
  fDeepDip    = if time >= 1.0 and time < 1.50 then 56.0 else 60.0;
  fTwoDips    = if (time >= 0.5 and time < 0.65) or (time >= 0.8 and time < 0.95) then 56.5 else 60.0;
  fMultiStage = if time >= 0.5 and time < 0.705 then 56.5 else 60.0;

  ufRideThrough.f_in = fDipShort;
  ufTripLatched.f_in = fDipLatch;
  ofTrip.f_in = fOverFreq;
  instPickup.f_in = fDeepDip;
  instTrip.f_in = fDeepDip;
  nonCumulative.f_in = fTwoDips;
  multiStage.f_in = fMultiStage;

  annotation (
    experiment(StopTime=2.0, Tolerance=1e-6),
    Documentation(info="<html>
<p>Deterministic signal-level unit test exercising seven <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT\">FRQTPAT</a> scenarios: ride-through timer reset, breaker-delay latching after pickup timeout, over-frequency tripping, instantaneous pickup (<code>TP = 0</code>), instantaneous trip (<code>TP = TB = 0</code>), non-cumulative reset across sequential dips, and a single 4-stage array relay (<code>FL = {58.5, 57.0, 57.0, 0.0}</code>, <code>FU = {60.5, 62.0, 62.0, 100.0}</code>, <code>TP = {300.0, 300.0, 0.20, 0.20}</code>, <code>TB = {0.01, 0.01, 0.01, 0.01}</code>).</p>
</html>"));
end TestFRQTPATLogic;
