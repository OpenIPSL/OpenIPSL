within OpenIPSL.Tests.Controls.PSAT.TG;
model TGTypeVI_Sn200_TwoUnits
  "Two 100 MVA units with TG type VI in parallel on SMIBPSAT: the reference for TGTypeVI_Sn200"
  extends OpenIPSL.Tests.BaseClasses.SMIBPSAT;
  parameter OpenIPSL.Types.PerUnit pm01(fixed=false)
    "Initial mechanical power of machine1, on the system base";
  parameter OpenIPSL.Types.PerUnit pm02(fixed=false)
    "Initial mechanical power of machine2, on the system base";
  OpenIPSL.Electrical.Machines.PSAT.Order4 machine1(
    Sn=100000000,
    Vn=400000,
    V_b=400000,
    v_0=1,
    angle_0=0.0706207995986839,
    P_0=20000000,
    Q_0=2708291.01831006,
    ra=0.001,
    x1d=0.3,
    M=13,
    D=2,
    xd=1.8,
    xq=1.7,
    x1q=0.55,
    T1d0=8,
    T1q0=0.4) "100 MVA unit, half of the unit of TGTypeVI_Sn200"
    annotation (Placement(transformation(extent={{-88,30},{-48,70}})));
  OpenIPSL.Electrical.Controls.PSAT.TG.TGTypeVI tg1(
    Ka=3.333333333,
    Ta=0.07,
    Td=0.01,
    beta=2,
    dref=0,
    gmax=0.97518,
    gmin=0.01,
    vmax=0.1,
    vmin=-0.1,
    Kp=1.163,
    Ki=0.105,
    Kd=0.2,
    Tw=2.67,
    Rp=0.04,
    po=pm01) "Machine base equal to the system base: the data as given, gnorm at its default"
    annotation (Placement(transformation(extent={{-124,12},{-100,36}})));
  OpenIPSL.Electrical.Machines.PSAT.Order4 machine2(
    Sn=100000000,
    Vn=400000,
    V_b=400000,
    v_0=1,
    angle_0=0.0706207995986839,
    P_0=20000000,
    Q_0=2708291.01831006,
    ra=0.001,
    x1d=0.3,
    M=13,
    D=2,
    xd=1.8,
    xq=1.7,
    x1q=0.55,
    T1d0=8,
    T1q0=0.4) "100 MVA unit, the other half"
    annotation (Placement(transformation(extent={{-88,-40},{-48,0}})));
  OpenIPSL.Electrical.Controls.PSAT.TG.TGTypeVI tg2(
    Ka=3.333333333,
    Ta=0.07,
    Td=0.01,
    beta=2,
    dref=0,
    gmax=0.97518,
    gmin=0.01,
    vmax=0.1,
    vmin=-0.1,
    Kp=1.163,
    Ki=0.105,
    Kd=0.2,
    Tw=2.67,
    Rp=0.04,
    po=pm02) "As tg1"
    annotation (Placement(transformation(extent={{-124,-58},{-100,-34}})));
  Modelica.Blocks.Sources.Step wrefStep(
    height=0.008,
    offset=1,
    startTime=10) "Speed reference of both units, +0.008 pu at 10 s"
    annotation (Placement(transformation(extent={{-170,30},{-158,42}})));
  Modelica.Blocks.Sources.Constant prefSet(k=machine1.P_0/SysData.S_b)
    "Power reference of each unit: its initial electrical power, on the system base"
    annotation (Placement(transformation(extent={{-170,-6},{-158,6}})));
initial equation
  pm01 = machine1.pm0;
  pm02 = machine2.pm0;
equation
  connect(machine1.p, GEN1.p)
    annotation (Line(points={{-48,50},{-36,50},{-36,0},{-30,0}}, color={0,0,255}));
  connect(machine1.vf0, machine1.vf)
    annotation (Line(points={{-84,72},{-84,74},{-96,74},{-96,60},{-92,60}}, color={0,0,127}));
  connect(tg1.Pm, machine1.pm)
    annotation (Line(points={{-98.8,24},{-96,24},{-96,40},{-92,40}}, color={0,0,127}));
  connect(machine1.w, tg1.we)
    annotation (Line(points={{-46,68},{-40,68},{-40,77},{-140,77},{-140,27.6},{-126.4,27.6}}, color={0,0,127}));
  connect(machine1.P, tg1.pe)
    annotation (Line(points={{-46,44},{-42,44},{-42,6},{-136,6},{-136,20.4},{-126.4,20.4}}, color={0,0,127}));
  connect(wrefStep.y, tg1.wref)
    annotation (Line(points={{-157.4,36},{-148,36},{-148,33.6},{-126.4,33.6}}, color={0,0,127}));
  connect(prefSet.y, tg1.pref)
    annotation (Line(points={{-157.4,0},{-152,0},{-152,14.4},{-126.4,14.4}}, color={0,0,127}));
  connect(machine2.p, GEN1.p)
    annotation (Line(points={{-48,-20},{-36,-20},{-36,0},{-30,0}}, color={0,0,255}));
  connect(machine2.vf0, machine2.vf)
    annotation (Line(points={{-84,2},{-84,4},{-96,4},{-96,-10},{-92,-10}}, color={0,0,127}));
  connect(tg2.Pm, machine2.pm)
    annotation (Line(points={{-98.8,-46},{-96,-46},{-96,-30},{-92,-30}}, color={0,0,127}));
  connect(machine2.w, tg2.we)
    annotation (Line(points={{-46,-2},{-40,-2},{-40,-66},{-140,-66},{-140,-42.4},{-126.4,-42.4}}, color={0,0,127}));
  connect(machine2.P, tg2.pe)
    annotation (Line(points={{-46,-26},{-42,-26},{-42,-62},{-136,-62},{-136,-49.6},{-126.4,-49.6}}, color={0,0,127}));
  connect(wrefStep.y, tg2.wref)
    annotation (Line(points={{-157.4,36},{-148,36},{-148,-36.4},{-126.4,-36.4}}, color={0,0,127}));
  connect(prefSet.y, tg2.pref)
    annotation (Line(points={{-157.4,0},{-152,0},{-152,-55.6},{-126.4,-55.6}}, color={0,0,127}));
  annotation (Diagram(coordinateSystem(extent={{-180,-100},{100,100}})),
    experiment(StopTime=30, Tolerance=1e-06),
    Documentation(info="<html>
<p>The unit of <a href=\"modelica://OpenIPSL.Tests.Controls.PSAT.TG.TGTypeVI_Sn200\">TGTypeVI_Sn200</a> split into two
identical units of 100 MVA in parallel at <code>GEN1</code> of
<a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIBPSAT\">SMIBPSAT</a>, each with half the power, the same per-unit
machine data and the same governor, <a href=\"modelica://OpenIPSL.Electrical.Controls.PSAT.TG.TGTypeVI\">TGTypeVI</a>.
The same disturbances: the fault at bus <code>FAULT</code> from 2 s to 2.15 s and a step of +0.008 pu in the speed
reference at 10 s.</p>
<h4>Why this test exists</h4>
<p>Each unit is rated at the system base, so its governor data need no conversion and <code>gnorm</code> keeps its
default, <code>gmax - gmin</code>: this model does not depend on how a rating off the system base is handled. It is
the reference for <code>TGTypeVI_Sn200</code>: one unit of 200 MVA must behave exactly as these two. Added by
OpenIPSL/OpenIPSL#465.</p>
<h4>What to plot</h4>
<ul>
<li><code>machine1.pm + machine2.pm</code> against <code>machine.pm</code> of <code>TGTypeVI_Sn200</code>, and
<code>machine1.w</code> against its <code>machine.w</code>.</li>
<li><code>machine1</code> and <code>machine2</code> are identical, so their trajectories are equal.</li>
</ul>
</html>"));
end TGTypeVI_Sn200_TwoUnits;
