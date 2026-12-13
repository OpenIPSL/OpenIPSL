within OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.GFM_GFL_IBR_PWM_Model;
block GFM_GFL_IBR_PWM_Model "GFM-GFL-IBR-PWM (GFM-GFL-IBR-PWM-Model 1.1.0.0): one DLL call per base sample of 1e-05 s, outputs held"
  parameter Parameters par "DLL parameters (ParametersInfo order, DLL units)"
    annotation (choicesAllMatching=true, Placement(transformation(extent={{-10,70},{10,90}})));
  parameter Real u_start[12]=zeros(12) "Scalar inputs at time zero handed to Model_Initialize, DLL order and units: Va (kV), Vb (kV), Vc (kV), Ia (kA), Ib (kA), Ic (kA), IaL1 (kA), IbL1 (kA), IcL1 (kA), Pref (MW), Qref (Mvar), Vref (pu)"
    annotation (Dialog(group="Initialization"));
  parameter Real y_start[12]=zeros(12) "Scalar outputs at time zero handed to Model_Initialize, DLL order and units: Ea (kV), Eb (kV), Ec (kV), Idref (pu), Id (pu), Iqref (pu), Iq (pu), Vd (pu), Vq (pu), Freq_pll (Hz), Pout (MW), Qout (Mvar)"
    annotation (Dialog(group="Initialization"));
  parameter Integer simToolMode=1 "SimTool_EMT_RMS_Mode handed to the DLL: 1 EMT, 2 RMS (Model_Info declares EMT_RMS_Mode = 0)"
    annotation (Dialog(group="Initialization"));
  final parameter Modelica.Units.SI.Time Ts=Functions.sampleTime() "Base sample time of the DLL, read from the library (1e-05 s when generated)";
  final parameter Real parameterVector[41]={par.Vbase, par.Sbase, par.Vdcbase, par.KpI, par.KiI, par.Wtype, par.KpPLL, par.KiPLL, par.del_f_limit, par.KpP, par.KiP, par.Qflag, par.KpQ, par.KiQ, par.KpV, par.KiV, par.KpVq, par.KiVq, par.Imax, par.Pmax, par.Pmin, par.Qmax, par.Qmin, par.PQflag, par.KfDroop, par.KvDroop, par.K_POD, par.T_POD, par.T1_POD, par.T2_POD, par.POD_min, par.POD_max, par.Vdip, par.Vup, par.KpVdq, par.KiVdq, par.Tr, par.Rchoke, par.Lchoke, par.Cfilt, par.Rdamp} "The 41 parameters in ParametersInfo order";
  Modelica.Blocks.Interfaces.RealInput Va(unit="kV") "A phase point of control voltage [kV]"
    annotation (Placement(transformation(extent={{-140,60},{-100,100}})));
  Modelica.Blocks.Interfaces.RealInput Vb(unit="kV") "B phase point of control voltage [kV]"
    annotation (Placement(transformation(extent={{-140,45},{-100,85}})));
  Modelica.Blocks.Interfaces.RealInput Vc(unit="kV") "C phase point of control voltage [kV]"
    annotation (Placement(transformation(extent={{-140,31},{-100,71}})));
  Modelica.Blocks.Interfaces.RealInput Ia(unit="kA") "A phase point of control current [kA]"
    annotation (Placement(transformation(extent={{-140,16},{-100,56}})));
  Modelica.Blocks.Interfaces.RealInput Ib(unit="kA") "B phase point of control current [kA]"
    annotation (Placement(transformation(extent={{-140,2},{-100,42}})));
  Modelica.Blocks.Interfaces.RealInput Ic(unit="kA") "C phase point of control current [kA]"
    annotation (Placement(transformation(extent={{-140,-13},{-100,27}})));
  Modelica.Blocks.Interfaces.RealInput IaL1(unit="kA") "A phase before capacitor current [kA]"
    annotation (Placement(transformation(extent={{-140,-27},{-100,13}})));
  Modelica.Blocks.Interfaces.RealInput IbL1(unit="kA") "B phase before capacitor current [kA]"
    annotation (Placement(transformation(extent={{-140,-42},{-100,-2}})));
  Modelica.Blocks.Interfaces.RealInput IcL1(unit="kA") "C phase before capacitor current [kA]"
    annotation (Placement(transformation(extent={{-140,-56},{-100,-16}})));
  Modelica.Blocks.Interfaces.RealInput Pref(unit="MW") "Active power reference [MW]"
    annotation (Placement(transformation(extent={{-140,-71},{-100,-31}})));
  Modelica.Blocks.Interfaces.RealInput Qref(unit="Mvar") "Reactive power reference [Mvar]"
    annotation (Placement(transformation(extent={{-140,-85},{-100,-45}})));
  Modelica.Blocks.Interfaces.RealInput Vref(unit="1") "Voltage magnitude reference [pu]"
    annotation (Placement(transformation(extent={{-140,-100},{-100,-60}})));
  Modelica.Blocks.Interfaces.RealOutput Ea(unit="kV") "A phase inverter voltage [kV], held between samples"
    annotation (Placement(transformation(extent={{100,70},{120,90}})));
  Modelica.Blocks.Interfaces.RealOutput Eb(unit="kV") "B phase inverter voltage [kV], held between samples"
    annotation (Placement(transformation(extent={{100,55},{120,75}})));
  Modelica.Blocks.Interfaces.RealOutput Ec(unit="kV") "C phase inverter voltage [kV], held between samples"
    annotation (Placement(transformation(extent={{100,41},{120,61}})));
  Modelica.Blocks.Interfaces.RealOutput Idref(unit="1") "d reference current [pu], held between samples"
    annotation (Placement(transformation(extent={{100,26},{120,46}})));
  Modelica.Blocks.Interfaces.RealOutput Id(unit="1") "d axis current [pu], held between samples"
    annotation (Placement(transformation(extent={{100,12},{120,32}})));
  Modelica.Blocks.Interfaces.RealOutput Iqref(unit="1") "q reference current [pu], held between samples"
    annotation (Placement(transformation(extent={{100,-3},{120,17}})));
  Modelica.Blocks.Interfaces.RealOutput Iq(unit="1") "q axis current [pu], held between samples"
    annotation (Placement(transformation(extent={{100,-17},{120,3}})));
  Modelica.Blocks.Interfaces.RealOutput Vd(unit="1") "d axis voltage [pu], held between samples"
    annotation (Placement(transformation(extent={{100,-32},{120,-12}})));
  Modelica.Blocks.Interfaces.RealOutput Vq(unit="1") "q axis voltage [pu], held between samples"
    annotation (Placement(transformation(extent={{100,-46},{120,-26}})));
  Modelica.Blocks.Interfaces.RealOutput Freq_pll(unit="Hz") "PLL frequency [Hz], held between samples"
    annotation (Placement(transformation(extent={{100,-61},{120,-41}})));
  Modelica.Blocks.Interfaces.RealOutput Pout(unit="MW") "Output active power [MW], held between samples"
    annotation (Placement(transformation(extent={{100,-75},{120,-55}})));
  Modelica.Blocks.Interfaces.RealOutput Qout(unit="Mvar") "Output reactive power [Mvar], held between samples"
    annotation (Placement(transformation(extent={{100,-90},{120,-70}})));
  Real u[12](unit={"kV", "kV", "kV", "kA", "kA", "kA", "kA", "kA", "kA", "MW", "Mvar", "1"}) "The 12 scalar inputs handed to the DLL at the last call, in its order and units";
  Integer status(start=0, fixed=true) "Return code of the last DLL step: 0 ok, 1 message, 2 error, -1 no instance, -2 size mismatch";
protected
  Instance dll=Instance(parameterVector, u_start, y_start, simToolMode) "One DLL instance";
  discrete Real y_k[12](start=y_start, each fixed=true, unit={"kV", "kV", "kV", "1", "1", "1", "1", "1", "1", "Hz", "MW", "Mvar"}) "Scalar outputs of the last DLL call, DLL order";
initial algorithm
  assert(Ts > 0, "GFM_GFL_IBR_PWM_Model: the library GFM_GFL_IBR returned a non-positive base sample time.");
  assert(Functions.count(0) == 12 and Functions.count(1) == 12 and Functions.count(2) == 41 and Functions.count(3) == 36,
    "GFM_GFL_IBR_PWM_Model: the library GFM_GFL_IBR reports " + String(Functions.count(0)) + " inputs, " + String(Functions.count(1))
     + " outputs, " + String(Functions.count(2)) + " parameters and " + String(Functions.count(3))
     + " double states; this block was generated for 12, 12, 41 and 36 (GFM-GFL-IBR-PWM-Model 1.1.0.0).");
equation
  u = {Va, Vb, Vc, Ia, Ib, Ic, IaL1, IbL1, IcL1, Pref, Qref, Vref};
  when sample(0, Ts) then
    (y_k, status) = Functions.step(dll, time, u, 12);
  end when;
  assert(status == 0 or status == 1, "GFM_GFL_IBR_PWM_Model: the DLL returned status " + String(status)
     + " (2 error, -1 instance not created, -2 size mismatch); its message is on the standard error stream of the simulation.");
  Ea = y_k[1];
  Eb = y_k[2];
  Ec = y_k[3];
  Idref = y_k[4];
  Id = y_k[5];
  Iqref = y_k[6];
  Iq = y_k[7];
  Vd = y_k[8];
  Vq = y_k[9];
  Freq_pll = y_k[10];
  Pout = y_k[11];
  Qout = y_k[12];
  annotation (
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(extent={{-100,100},{100,-100}}, lineColor={28,108,200}, fillColor={255,255,255}, fillPattern=FillPattern.Solid),
        Text(extent={{-80,40},{80,-20}}, textColor={28,108,200}, textString="DLL"),
        Text(extent={{-100,-40},{100,-80}}, textColor={0,0,0}, textString="GFM_GFL_IBR"),
        Text(extent={{-100,140},{100,100}}, textColor={0,0,255}, textString="%name")}),
    Documentation(info="<html>
<p>
The IEEE/CIGRE DLL model <strong>GFM-GFL-IBR-PWM-Model</strong> 1.1.0.0 as a sampled block. The inputs are handed to the DLL once per base sample in <code>when sample(0, Ts)</code> with the simulation time, <code>Ts</code> being read from the library, and the outputs are held between samples (zero-order hold), as in the host loop of the standard. Every sample is a time event, so every solver steps the DLL at the same instants; explicit Euler with the step <code>Ts</code> is the cheapest setting.
</p>
<h4>Ports</h4>
<p>
The connectors carry the DLL's units: the unit text of Model_Info is in every description in square brackets, and the values are those the DLL reads and writes (no conversion). They also carry a Modelica <code>unit</code> attribute where the DLL's unit text has a known spelling (<code>pu</code> is written as <code>1</code>). The DLL's signal vectors <code>u</code> and <code>y_k</code> declare one unit per element (an array modifier of the <code>unit</code> attribute, Modelica Language Specification 3.6 section 7.2.5), so that a unit checker verifies every element against its connector. OpenModelica 1.27.1 gives an array the unit of its first element and warns on every element of another unit; regenerate with <code>--units-hidden</code> for a block that is silent there.
</p>
<table cellspacing=\"0\" cellpadding=\"2\" border=\"1\">
<tr><th>Kind</th><th>Connector</th><th>DLL name</th><th>Description</th><th>DLL unit</th><th>Width</th></tr>
<tr><td>input</td><td>Va</td><td>Va</td><td>A phase point of control voltage</td><td>kV</td><td>1</td></tr>
<tr><td>input</td><td>Vb</td><td>Vb</td><td>B phase point of control voltage</td><td>kV</td><td>1</td></tr>
<tr><td>input</td><td>Vc</td><td>Vc</td><td>C phase point of control voltage</td><td>kV</td><td>1</td></tr>
<tr><td>input</td><td>Ia</td><td>Ia</td><td>A phase point of control current</td><td>kA</td><td>1</td></tr>
<tr><td>input</td><td>Ib</td><td>Ib</td><td>B phase point of control current</td><td>kA</td><td>1</td></tr>
<tr><td>input</td><td>Ic</td><td>Ic</td><td>C phase point of control current</td><td>kA</td><td>1</td></tr>
<tr><td>input</td><td>IaL1</td><td>IaL1</td><td>A phase before capacitor current</td><td>kA</td><td>1</td></tr>
<tr><td>input</td><td>IbL1</td><td>IbL1</td><td>B phase before capacitor current</td><td>kA</td><td>1</td></tr>
<tr><td>input</td><td>IcL1</td><td>IcL1</td><td>C phase before capacitor current</td><td>kA</td><td>1</td></tr>
<tr><td>input</td><td>Pref</td><td>Pref</td><td>Active power reference</td><td>MW</td><td>1</td></tr>
<tr><td>input</td><td>Qref</td><td>Qref</td><td>Reactive power reference</td><td>Mvar</td><td>1</td></tr>
<tr><td>input</td><td>Vref</td><td>Vref</td><td>Voltage magnitude reference</td><td>pu</td><td>1</td></tr>
<tr><td>output</td><td>Ea</td><td>Ea</td><td>A phase inverter voltage</td><td>kV</td><td>1</td></tr>
<tr><td>output</td><td>Eb</td><td>Eb</td><td>B phase inverter voltage</td><td>kV</td><td>1</td></tr>
<tr><td>output</td><td>Ec</td><td>Ec</td><td>C phase inverter voltage</td><td>kV</td><td>1</td></tr>
<tr><td>output</td><td>Idref</td><td>Idref</td><td>d reference current</td><td>pu</td><td>1</td></tr>
<tr><td>output</td><td>Id</td><td>Id</td><td>d axis current</td><td>pu</td><td>1</td></tr>
<tr><td>output</td><td>Iqref</td><td>Iqref</td><td>q reference current</td><td>pu</td><td>1</td></tr>
<tr><td>output</td><td>Iq</td><td>Iq</td><td>q axis current</td><td>pu</td><td>1</td></tr>
<tr><td>output</td><td>Vd</td><td>Vd</td><td>d axis voltage</td><td>pu</td><td>1</td></tr>
<tr><td>output</td><td>Vq</td><td>Vq</td><td>q axis voltage</td><td>pu</td><td>1</td></tr>
<tr><td>output</td><td>Freq_pll</td><td>Freq_pll</td><td>PLL frequency</td><td>Hz</td><td>1</td></tr>
<tr><td>output</td><td>Pout</td><td>Pout</td><td>Output active power</td><td>MW</td><td>1</td></tr>
<tr><td>output</td><td>Qout</td><td>Qout</td><td>Output reactive power</td><td>Mvar</td><td>1</td></tr>
</table>
<h4>Parameters and initialization</h4>
<p>
<code>par</code> is the record of the DLL's parameters (<a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.GFM_GFL_IBR_PWM_Model.Parameters\">Parameters</a>, defaults from <code>ParametersInfo</code>). <code>u_start</code> and <code>y_start</code> are the inputs and outputs at time zero that <code>Model_Initialize</code> works from (zero by default: the DLL starts from rest; a steady start needs the operating point's values, which Model_Info cannot tell). <code>simToolMode</code> is the mode handed to the DLL. The DLL's sample time and its input, output, parameter and double-state counts are read from the library at initialization and asserted against the counts this block was generated for.
</p>
<h4>Errors</h4>
<p>
A step status other than 0 or 1 stops the simulation; the DLL's own message (<code>LastErrorMessage</code>) is on the standard error stream, written by the adapter.
</p>
<p>
Generated by <code>tb958mo.py</code> 0.4.0 (2026-12-12) from <code>Model_GetInfo()</code> of the library <code>GFM_GFL_IBR</code> (Model_Info fingerprint <code>b2dcbf2690acc11da4b0bf3835fec0c28be5cda9dee67fcb866e96b92cef6f89</code>). Regenerate rather than edit.
</p>
</html>"));
end GFM_GFL_IBR_PWM_Model;
