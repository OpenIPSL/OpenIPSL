within OpenIPSL.Tests.Controls.PSAT.TG;
model TGTypeVI_Sn200
  "TG type VI on a 200 MVA machine on a 100 MVA system base, on SMIBPSAT: must behave as the two 100 MVA units of TGTypeVI_Sn200_TwoUnits"
  extends OpenIPSL.Tests.BaseClasses.SMIBPSAT;
  parameter Real k(unit="1")=machine.Sn/SysData.S_b
    "Machine rating over the system base, Sn/S_b; converts the governor data from the machine base to the system base";
  parameter OpenIPSL.Types.PerUnit pm0(fixed=false)
    "Initial mechanical power of the machine, on the system base";
  OpenIPSL.Electrical.Machines.PSAT.Order4 machine(
    Sn=200000000,
    Vn=400000,
    V_b=400000,
    v_0=1,
    angle_0=0.0706207995986839,
    P_0=40000000,
    Q_0=5416582.03662012,
    ra=0.001,
    x1d=0.3,
    M=13,
    D=2,
    xd=1.8,
    xq=1.7,
    x1q=0.55,
    T1d0=8,
    T1q0=0.4) "200 MVA unit, its data on its own base"
    annotation (Placement(transformation(extent={{-88,30},{-48,70}})));
  OpenIPSL.Electrical.Controls.PSAT.TG.TGTypeVI tg(
    Ka=3.333333333,
    Ta=0.07,
    Td=0.01,
    beta=2,
    dref=0,
    gmax=0.97518*k,
    gmin=0.01*k,
    vmax=0.1*k,
    vmin=-0.1*k,
    Kp=1.163*k,
    Ki=0.105*k,
    Kd=0.2*k,
    Tw=2.67/k,
    Rp=0.04/k,
    gnorm=0.97518 - 0.01,
    po=pm0)
    "Gate limits, rates and gains on the system base; the gate normalisation on the machine base"
    annotation (Placement(transformation(extent={{-124,12},{-100,36}})));
  Modelica.Blocks.Sources.Step wrefStep(
    height=0.008,
    offset=1,
    startTime=10) "Speed reference, +0.008 pu at 10 s"
    annotation (Placement(transformation(extent={{-170,30},{-158,42}})));
  Modelica.Blocks.Sources.Constant prefSet(k=machine.P_0/SysData.S_b)
    "Power reference: the initial electrical power of the unit, on the system base"
    annotation (Placement(transformation(extent={{-170,-6},{-158,6}})));
initial equation
  pm0 = machine.pm0;
equation
  connect(machine.p, GEN1.p)
    annotation (Line(points={{-48,50},{-36,50},{-36,0},{-30,0}}, color={0,0,255}));
  connect(machine.vf0, machine.vf)
    annotation (Line(points={{-84,72},{-84,74},{-96,74},{-96,60},{-92,60}}, color={0,0,127}));
  connect(tg.Pm, machine.pm)
    annotation (Line(points={{-98.8,24},{-96,24},{-96,40},{-92,40}}, color={0,0,127}));
  connect(machine.w, tg.we)
    annotation (Line(points={{-46,68},{-40,68},{-40,77},{-140,77},{-140,27.6},{-126.4,27.6}}, color={0,0,127}));
  connect(machine.P, tg.pe)
    annotation (Line(points={{-46,44},{-42,44},{-42,6},{-136,6},{-136,20.4},{-126.4,20.4}}, color={0,0,127}));
  connect(wrefStep.y, tg.wref)
    annotation (Line(points={{-157.4,36},{-148,36},{-148,33.6},{-126.4,33.6}}, color={0,0,127}));
  connect(prefSet.y, tg.pref)
    annotation (Line(points={{-157.4,0},{-152,0},{-152,14.4},{-126.4,14.4}}, color={0,0,127}));
  annotation (Diagram(coordinateSystem(extent={{-180,-100},{100,100}})),
    experiment(StopTime=30, Tolerance=1e-06),
    Documentation(info="<html>
<p>The PSAT hydro turbine and governor of type 6,
<a href=\"modelica://OpenIPSL.Electrical.Controls.PSAT.TG.TGTypeVI\">TGTypeVI</a>, on a PSAT order 4 machine rated
200 MVA, at <code>GEN1</code> of <a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIBPSAT\">SMIBPSAT</a>, whose
system base is 100 MVA. Two disturbances: the fault of <code>SMIBPSAT</code> at bus <code>FAULT</code> from 2 s to
2.15 s, and a step of +0.008 pu in the speed reference at 10 s.</p>
<h4>Why this test exists</h4>
<p>The governor data are those of a unit on its own base. Off the system base, the gate limits and rates and the
gains <code>Kp</code>, <code>Ki</code>, <code>Kd</code> are taken times <code>k = Sn/S_b</code>, and <code>Tw</code>
and <code>Rp</code> over <code>k</code>, so that the gate, the water flow and the mechanical power are on the system
base, as the machine expects them. The gate normalisation <code>gnorm</code> stays the gate range on the machine
base, <code>0.97518 - 0.01</code>: the turbine needs the gate opening as a fraction of the unit's own range. Before
OpenIPSL/OpenIPSL#465 <code>TGTypeVI</code> used <code>gmax - gmin</code> for both, and so normalised the gate by the
range on the system base, <code>k</code> times too large.</p>
<p>Its check is <a href=\"modelica://OpenIPSL.Tests.Controls.PSAT.TG.TGTypeVI_Sn200_TwoUnits\">TGTypeVI_Sn200_TwoUnits</a>:
the same unit split into two identical 100 MVA units in parallel, each on its own base equal to the system base, so
<code>k = 1</code> and nothing is converted. One unit of 200 MVA must behave exactly as two of 100 MVA. It is also the
library twin of the unit test <code>ut_tg_type6_sn200</code> of PSAT-2-Modelica, a private developer tool of the
OpenIPSL development team (the same network, operating
point, machine and governor data). Added by OpenIPSL/OpenIPSL#465.</p>
<h4>What to plot</h4>
<ul>
<li><code>machine.pm</code> against the sum <code>machine1.pm + machine2.pm</code> of
<code>TGTypeVI_Sn200_TwoUnits</code>, and <code>machine.w</code> against <code>machine1.w</code>: equal through the
fault and the reference step.</li>
<li>Without the modifier <code>gnorm</code> (the default <code>gmax - gmin</code>, here the range on the system
base) the turbine sees half the gate, and in the 20 s after the reference step the mechanical power rises about half
as much as that of the two units.</li>
</ul>
</html>"));
end TGTypeVI_Sn200;
