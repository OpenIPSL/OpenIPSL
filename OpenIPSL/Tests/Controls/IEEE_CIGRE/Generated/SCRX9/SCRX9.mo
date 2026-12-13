within OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.SCRX9;
block SCRX9 "SCRX9 - Bus fed or Solid Fed Static Exciter (SCRX9 1.1.0.0): one DLL call per base sample of 0.005 s, outputs held"
  parameter Parameters par "DLL parameters (ParametersInfo order, DLL units)"
    annotation (choicesAllMatching=true, Placement(transformation(extent={{-10,70},{10,90}})));
  parameter Real u_start[7]=zeros(7) "Scalar inputs at time zero handed to Model_Initialize, DLL order and units: VRef (pu), Ec (pu), Vs (pu), IFD (pu), VT (pu), VUEL (pu), VOEL (pu)"
    annotation (Dialog(group="Initialization"));
  parameter Real y_start[1]=zeros(1) "Scalar outputs at time zero handed to Model_Initialize, DLL order and units: EFD (pu)"
    annotation (Dialog(group="Initialization"));
  parameter Integer simToolMode=1 "SimTool_EMT_RMS_Mode handed to the DLL: 1 EMT, 2 RMS (Model_Info declares EMT_RMS_Mode = 0)"
    annotation (Dialog(group="Initialization"));
  final parameter Modelica.Units.SI.Time Ts=Functions.sampleTime() "Base sample time of the DLL, read from the library (0.005 s when generated)";
  final parameter Real parameterVector[8]={par.TAdTB, par.TB, par.K, par.TE, par.EMin, par.EMax, par.CSwitch, par.RCdRFD} "The 8 parameters in ParametersInfo order";
  Modelica.Blocks.Interfaces.RealInput VRef(unit="1") "Reference voltage [pu]"
    annotation (Placement(transformation(extent={{-140,60},{-100,100}})));
  Modelica.Blocks.Interfaces.RealInput Ec(unit="1") "Measured voltage [pu]"
    annotation (Placement(transformation(extent={{-140,33},{-100,73}})));
  Modelica.Blocks.Interfaces.RealInput Vs(unit="1") "Stabilizer signal [pu]"
    annotation (Placement(transformation(extent={{-140,7},{-100,47}})));
  Modelica.Blocks.Interfaces.RealInput IFD(unit="1") "Field Current [pu]"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealInput VT(unit="1") "Terminal voltage [pu]"
    annotation (Placement(transformation(extent={{-140,-47},{-100,-7}})));
  Modelica.Blocks.Interfaces.RealInput VUEL(unit="1") "Under excitation limit [pu]"
    annotation (Placement(transformation(extent={{-140,-73},{-100,-33}})));
  Modelica.Blocks.Interfaces.RealInput VOEL(unit="1") "Over excitation limit [pu]"
    annotation (Placement(transformation(extent={{-140,-100},{-100,-60}})));
  Modelica.Blocks.Interfaces.RealOutput EFD(unit="1") "Output Field Voltage [pu], held between samples"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
  Real u[7](unit={"1", "1", "1", "1", "1", "1", "1"}) "The 7 scalar inputs handed to the DLL at the last call, in its order and units";
  Integer status(start=0, fixed=true) "Return code of the last DLL step: 0 ok, 1 message, 2 error, -1 no instance, -2 size mismatch";
protected
  Instance dll=Instance(parameterVector, u_start, y_start, simToolMode) "One DLL instance";
  discrete Real y_k[1](start=y_start, each fixed=true, unit={"1"}) "Scalar outputs of the last DLL call, DLL order";
initial algorithm
  assert(Ts > 0, "SCRX9: the library SCRX9 returned a non-positive base sample time.");
  assert(Functions.count(0) == 7 and Functions.count(1) == 1 and Functions.count(2) == 8 and Functions.count(3) == 6,
    "SCRX9: the library SCRX9 reports " + String(Functions.count(0)) + " inputs, " + String(Functions.count(1))
     + " outputs, " + String(Functions.count(2)) + " parameters and " + String(Functions.count(3))
     + " double states; this block was generated for 7, 1, 8 and 6 (SCRX9 1.1.0.0).");
equation
  u = {VRef, Ec, Vs, IFD, VT, VUEL, VOEL};
  when sample(0, Ts) then
    (y_k, status) = Functions.step(dll, time, u, 1);
  end when;
  assert(status == 0 or status == 1, "SCRX9: the DLL returned status " + String(status)
     + " (2 error, -1 instance not created, -2 size mismatch); its message is on the standard error stream of the simulation.");
  EFD = y_k[1];
  annotation (
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(extent={{-100,100},{100,-100}}, lineColor={28,108,200}, fillColor={255,255,255}, fillPattern=FillPattern.Solid),
        Text(extent={{-80,40},{80,-20}}, textColor={28,108,200}, textString="DLL"),
        Text(extent={{-100,-40},{100,-80}}, textColor={0,0,0}, textString="SCRX9"),
        Text(extent={{-100,140},{100,100}}, textColor={0,0,255}, textString="%name")}),
    Documentation(info="<html>
<p>
The IEEE/CIGRE DLL model <strong>SCRX9</strong> 1.1.0.0 as a sampled block. The inputs are handed to the DLL once per base sample in <code>when sample(0, Ts)</code> with the simulation time, <code>Ts</code> being read from the library, and the outputs are held between samples (zero-order hold), as in the host loop of the standard. Every sample is a time event, so every solver steps the DLL at the same instants; explicit Euler with the step <code>Ts</code> is the cheapest setting.
</p>
<h4>Ports</h4>
<p>
The connectors carry the DLL's units: the unit text of Model_Info is in every description in square brackets, and the values are those the DLL reads and writes (no conversion). They also carry a Modelica <code>unit</code> attribute where the DLL's unit text has a known spelling (<code>pu</code> is written as <code>1</code>). The DLL's signal vectors <code>u</code> and <code>y_k</code> declare one unit per element (an array modifier of the <code>unit</code> attribute, Modelica Language Specification 3.6 section 7.2.5), so that a unit checker verifies every element against its connector. OpenModelica 1.27.1 gives an array the unit of its first element and warns on every element of another unit; regenerate with <code>--units-hidden</code> for a block that is silent there.
</p>
<table cellspacing=\"0\" cellpadding=\"2\" border=\"1\">
<tr><th>Kind</th><th>Connector</th><th>DLL name</th><th>Description</th><th>DLL unit</th><th>Width</th></tr>
<tr><td>input</td><td>VRef</td><td>VRef</td><td>Reference voltage</td><td>pu</td><td>1</td></tr>
<tr><td>input</td><td>Ec</td><td>Ec</td><td>Measured voltage</td><td>pu</td><td>1</td></tr>
<tr><td>input</td><td>Vs</td><td>Vs</td><td>Stabilizer signal</td><td>pu</td><td>1</td></tr>
<tr><td>input</td><td>IFD</td><td>IFD</td><td>Field Current</td><td>pu</td><td>1</td></tr>
<tr><td>input</td><td>VT</td><td>VT</td><td>Terminal voltage</td><td>pu</td><td>1</td></tr>
<tr><td>input</td><td>VUEL</td><td>VUEL</td><td>Under excitation limit</td><td>pu</td><td>1</td></tr>
<tr><td>input</td><td>VOEL</td><td>VOEL</td><td>Over excitation limit</td><td>pu</td><td>1</td></tr>
<tr><td>output</td><td>EFD</td><td>EFD</td><td>Output Field Voltage</td><td>pu</td><td>1</td></tr>
</table>
<h4>Parameters and initialization</h4>
<p>
<code>par</code> is the record of the DLL's parameters (<a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.SCRX9.Parameters\">Parameters</a>, defaults from <code>ParametersInfo</code>). <code>u_start</code> and <code>y_start</code> are the inputs and outputs at time zero that <code>Model_Initialize</code> works from (zero by default: the DLL starts from rest; a steady start needs the operating point's values, which Model_Info cannot tell). <code>simToolMode</code> is the mode handed to the DLL. The DLL's sample time and its input, output, parameter and double-state counts are read from the library at initialization and asserted against the counts this block was generated for.
</p>
<h4>Errors</h4>
<p>
A step status other than 0 or 1 stops the simulation; the DLL's own message (<code>LastErrorMessage</code>) is on the standard error stream, written by the adapter.
</p>
<p>
Generated by <code>tb958mo.py</code> 0.4.0 (2026-12-12) from <code>Model_GetInfo()</code> of the library <code>SCRX9</code> (Model_Info fingerprint <code>237ccfb540abc83edee37955fc7708fd6e98f9cc6c7cbf0620acbfad45b1c2c6</code>). Regenerate rather than edit.
</p>
</html>"));
end SCRX9;
