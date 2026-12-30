within OpenIPSL.Tests.Controls.PSAT.TG;
model TGTypeVI_ThreeRatings
  "TG type VI on 100, 50 and 200 MVA units at GEN1 of SMIBPSAT, on its 100 MVA system base: the same plant at three ratings must respond alike in pu of its own rating"
  extends OpenIPSL.Tests.BaseClasses.SMIBPSAT;
  parameter OpenIPSL.Types.PerUnit p1=0.6 "Power asked of every unit from 10 s, in pu of its own rating";
  parameter OpenIPSL.Types.PerUnit x=0.1 "Reactance of every unit's line, in pu of the unit's rating";
  parameter Real D(unit="1")=20
    "Damping coefficient of every machine, on its own base: the units have no stabiliser, and this damps their swing against the infinite bus";
  final parameter OpenIPSL.Types.PerUnit p0=40000000/350000000
    "Initial power of every unit, in pu of its own rating: the 40 MW at GEN1 in the power flow of SMIBPSAT, shared by rating";
  final parameter OpenIPSL.Types.PerUnit qG=5416582.03662012/350000000
    "Initial reactive power of every unit at GEN1, in pu of its own rating: that of the power flow of SMIBPSAT, shared by rating";
  final parameter OpenIPSL.Types.PerUnit v0=sqrt((1 + x*qG)^2 + (x*p0)^2) "Initial voltage at every unit's bus";
  final parameter OpenIPSL.Types.Angle angle0=GEN1.angle_0 + atan2(x*p0, 1 + x*qG)
    "Initial voltage angle at every unit's bus";
  final parameter OpenIPSL.Types.PerUnit q0=qG + x*(p0^2 + qG^2)
    "Initial reactive power of every unit at its bus, in pu of its own rating";
  parameter Real k100(unit="1")=machine100.Sn/SysData.S_b "Rating of the 100 MVA unit over the system base";
  parameter Real k50(unit="1")=machine50.Sn/SysData.S_b "Rating of the 50 MVA unit over the system base";
  parameter Real k200(unit="1")=machine200.Sn/SysData.S_b "Rating of the 200 MVA unit over the system base";
  parameter OpenIPSL.Types.PerUnit pm0_100(fixed=false)
    "Initial mechanical power of the 100 MVA unit, on the system base";
  parameter OpenIPSL.Types.PerUnit pm0_50(fixed=false)
    "Initial mechanical power of the 50 MVA unit, on the system base";
  parameter OpenIPSL.Types.PerUnit pm0_200(fixed=false)
    "Initial mechanical power of the 200 MVA unit, on the system base";
  OpenIPSL.Types.PerUnit p100=machine100.pm/k100 "Mechanical power of the 100 MVA unit, in pu of its own rating";
  OpenIPSL.Types.PerUnit p50=machine50.pm/k50 "Mechanical power of the 50 MVA unit, in pu of its own rating";
  OpenIPSL.Types.PerUnit p200=machine200.pm/k200 "Mechanical power of the 200 MVA unit, in pu of its own rating";
  OpenIPSL.Electrical.Machines.PSAT.Order2 machine100(
    Sn=100000000,
    Vn=400000,
    V_b=400000,
    v_0=v0,
    angle_0=angle0,
    P_0=p0*machine100.Sn,
    Q_0=q0*machine100.Sn,
    ra=0,
    x1d=0.3,
    M=13,
    D=D) "100 MVA unit, classical model, its data on its own base"
    annotation (Placement(transformation(extent={{-134,-20},{-94,20}})));
  OpenIPSL.Electrical.Controls.PSAT.TG.TGTypeVI tg100(
    Ka=3.333333333,
    Ta=0.07,
    Td=0.01,
    beta=2,
    dref=0,
    gmax=0.97518*k100,
    gmin=0.01*k100,
    vmax=0.1*k100,
    vmin=-0.1*k100,
    Kp=1.163*k100,
    Ki=0.105*k100,
    Kd=0.2*k100,
    Tw=2.67/k100,
    Rp=0.04/k100,
    gnorm=0.97518 - 0.01,
    po=pm0_100)
    "Gate limits, rates and gains on the system base; the gate normalisation on the machine base"
    annotation (Placement(transformation(extent={{-178,-22},{-154,2}})));
  OpenIPSL.Electrical.Buses.Bus G100(v_0=v0, angle_0=angle0) "Bus of the 100 MVA unit"
    annotation (Placement(transformation(extent={{-82,-10},{-62,10}})));
  OpenIPSL.Electrical.Branches.PwLine line100(
    R=0,
    X=x/k100,
    G=0,
    B=0) "Line of the 100 MVA unit to GEN1: x in pu of the unit's rating"
    annotation (Placement(transformation(extent={{-56,-4},{-44,4}})));
  Modelica.Blocks.Sources.Constant wref100(k=1) "Speed reference, 1 pu"
    annotation (Placement(transformation(extent={{-158,10},{-170,22}})));
  Modelica.Blocks.Sources.Step pref100(
    height=(p1 - p0)*k100,
    offset=p0*k100,
    startTime=10) "Power reference on the system base: from p0 to p1 of the unit's rating at 10 s"
    annotation (Placement(transformation(extent={{-222,-30},{-210,-18}})));
  OpenIPSL.Electrical.Machines.PSAT.Order2 machine50(
    Sn=50000000,
    Vn=400000,
    V_b=400000,
    v_0=v0,
    angle_0=angle0,
    P_0=p0*machine50.Sn,
    Q_0=q0*machine50.Sn,
    ra=0,
    x1d=0.3,
    M=13,
    D=D) "50 MVA unit, classical model, its data on its own base"
    annotation (Placement(transformation(extent={{-134,-96},{-94,-56}})));
  OpenIPSL.Electrical.Controls.PSAT.TG.TGTypeVI tg50(
    Ka=3.333333333,
    Ta=0.07,
    Td=0.01,
    beta=2,
    dref=0,
    gmax=0.97518*k50,
    gmin=0.01*k50,
    vmax=0.1*k50,
    vmin=-0.1*k50,
    Kp=1.163*k50,
    Ki=0.105*k50,
    Kd=0.2*k50,
    Tw=2.67/k50,
    Rp=0.04/k50,
    gnorm=0.97518 - 0.01,
    po=pm0_50)
    "Gate limits, rates and gains on the system base; the gate normalisation on the machine base"
    annotation (Placement(transformation(extent={{-178,-98},{-154,-74}})));
  OpenIPSL.Electrical.Buses.Bus G50(v_0=v0, angle_0=angle0) "Bus of the 50 MVA unit"
    annotation (Placement(transformation(extent={{-82,-86},{-62,-66}})));
  OpenIPSL.Electrical.Branches.PwLine line50(
    R=0,
    X=x/k50,
    G=0,
    B=0) "Line of the 50 MVA unit to GEN1: x in pu of the unit's rating"
    annotation (Placement(transformation(extent={{-56,-80},{-44,-72}})));
  Modelica.Blocks.Sources.Constant wref50(k=1) "Speed reference, 1 pu"
    annotation (Placement(transformation(extent={{-158,-66},{-170,-54}})));
  Modelica.Blocks.Sources.Step pref50(
    height=(p1 - p0)*k50,
    offset=p0*k50,
    startTime=10) "Power reference on the system base: from p0 to p1 of the unit's rating at 10 s"
    annotation (Placement(transformation(extent={{-222,-106},{-210,-94}})));
  OpenIPSL.Electrical.Machines.PSAT.Order2 machine200(
    Sn=200000000,
    Vn=400000,
    V_b=400000,
    v_0=v0,
    angle_0=angle0,
    P_0=p0*machine200.Sn,
    Q_0=q0*machine200.Sn,
    ra=0,
    x1d=0.3,
    M=13,
    D=D) "200 MVA unit, classical model, its data on its own base"
    annotation (Placement(transformation(extent={{-134,-172},{-94,-132}})));
  OpenIPSL.Electrical.Controls.PSAT.TG.TGTypeVI tg200(
    Ka=3.333333333,
    Ta=0.07,
    Td=0.01,
    beta=2,
    dref=0,
    gmax=0.97518*k200,
    gmin=0.01*k200,
    vmax=0.1*k200,
    vmin=-0.1*k200,
    Kp=1.163*k200,
    Ki=0.105*k200,
    Kd=0.2*k200,
    Tw=2.67/k200,
    Rp=0.04/k200,
    gnorm=0.97518 - 0.01,
    po=pm0_200)
    "Gate limits, rates and gains on the system base; the gate normalisation on the machine base"
    annotation (Placement(transformation(extent={{-178,-174},{-154,-150}})));
  OpenIPSL.Electrical.Buses.Bus G200(v_0=v0, angle_0=angle0) "Bus of the 200 MVA unit"
    annotation (Placement(transformation(extent={{-82,-162},{-62,-142}})));
  OpenIPSL.Electrical.Branches.PwLine line200(
    R=0,
    X=x/k200,
    G=0,
    B=0) "Line of the 200 MVA unit to GEN1: x in pu of the unit's rating"
    annotation (Placement(transformation(extent={{-56,-156},{-44,-148}})));
  Modelica.Blocks.Sources.Constant wref200(k=1) "Speed reference, 1 pu"
    annotation (Placement(transformation(extent={{-158,-142},{-170,-130}})));
  Modelica.Blocks.Sources.Step pref200(
    height=(p1 - p0)*k200,
    offset=p0*k200,
    startTime=10) "Power reference on the system base: from p0 to p1 of the unit's rating at 10 s"
    annotation (Placement(transformation(extent={{-222,-182},{-210,-170}})));
initial equation
  pm0_100 = machine100.pm0;
  pm0_50 = machine50.pm0;
  pm0_200 = machine200.pm0;
equation
  connect(machine100.p, G100.p)
    annotation (Line(points={{-94,0},{-72,0}}, color={0,0,255}));
  connect(G100.p, line100.p)
    annotation (Line(points={{-72,0},{-55.4,0}}, color={0,0,255}));
  connect(line100.n, GEN1.p)
    annotation (Line(points={{-44.6,0},{-30,0}}, color={0,0,255}));
  connect(machine100.vf0, machine100.vf)
    annotation (Line(points={{-130,22},{-130,26},{-144,26},{-144,10},{-138,10}}, color={0,0,127}));
  connect(tg100.Pm, machine100.pm)
    annotation (Line(points={{-152.8,-10},{-138,-10}}, color={0,0,127}));
  connect(machine100.w, tg100.we)
    annotation (Line(points={{-92,18},{-86,18},{-86,34},{-188,34},{-188,-6.4},{-180.4,-6.4}}, color={0,0,127}));
  connect(machine100.P, tg100.pe)
    annotation (Line(points={{-92,-6},{-86,-6},{-86,-34},{-230,-34},{-230,-13.6},{-180.4,-13.6}}, color={0,0,127}));
  connect(wref100.y, tg100.wref)
    annotation (Line(points={{-170.6,16},{-184,16},{-184,-0.4},{-180.4,-0.4}}, color={0,0,127}));
  connect(pref100.y, tg100.pref)
    annotation (Line(points={{-209.4,-24},{-194,-24},{-194,-19.6},{-180.4,-19.6}}, color={0,0,127}));
  connect(machine50.p, G50.p)
    annotation (Line(points={{-94,-76},{-72,-76}}, color={0,0,255}));
  connect(G50.p, line50.p)
    annotation (Line(points={{-72,-76},{-55.4,-76}}, color={0,0,255}));
  connect(line50.n, GEN1.p)
    annotation (Line(points={{-44.6,-76},{-38,-76},{-38,0},{-30,0}}, color={0,0,255}));
  connect(machine50.vf0, machine50.vf)
    annotation (Line(points={{-130,-54},{-130,-50},{-144,-50},{-144,-66},{-138,-66}}, color={0,0,127}));
  connect(tg50.Pm, machine50.pm)
    annotation (Line(points={{-152.8,-86},{-138,-86}}, color={0,0,127}));
  connect(machine50.w, tg50.we)
    annotation (Line(points={{-92,-58},{-86,-58},{-86,-42},{-188,-42},{-188,-82.4},{-180.4,-82.4}}, color={0,0,127}));
  connect(machine50.P, tg50.pe)
    annotation (Line(points={{-92,-82},{-86,-82},{-86,-110},{-230,-110},{-230,-89.6},{-180.4,-89.6}}, color={0,0,127}));
  connect(wref50.y, tg50.wref)
    annotation (Line(points={{-170.6,-60},{-184,-60},{-184,-76.4},{-180.4,-76.4}}, color={0,0,127}));
  connect(pref50.y, tg50.pref)
    annotation (Line(points={{-209.4,-100},{-194,-100},{-194,-95.6},{-180.4,-95.6}}, color={0,0,127}));
  connect(machine200.p, G200.p)
    annotation (Line(points={{-94,-152},{-72,-152}}, color={0,0,255}));
  connect(G200.p, line200.p)
    annotation (Line(points={{-72,-152},{-55.4,-152}}, color={0,0,255}));
  connect(line200.n, GEN1.p)
    annotation (Line(points={{-44.6,-152},{-38,-152},{-38,0},{-30,0}}, color={0,0,255}));
  connect(machine200.vf0, machine200.vf)
    annotation (Line(points={{-130,-130},{-130,-126},{-144,-126},{-144,-142},{-138,-142}}, color={0,0,127}));
  connect(tg200.Pm, machine200.pm)
    annotation (Line(points={{-152.8,-162},{-138,-162}}, color={0,0,127}));
  connect(machine200.w, tg200.we)
    annotation (Line(points={{-92,-134},{-86,-134},{-86,-118},{-188,-118},{-188,-158.4},{-180.4,-158.4}}, color={0,0,127}));
  connect(machine200.P, tg200.pe)
    annotation (Line(points={{-92,-158},{-86,-158},{-86,-186},{-230,-186},{-230,-165.6},{-180.4,-165.6}}, color={0,0,127}));
  connect(wref200.y, tg200.wref)
    annotation (Line(points={{-170.6,-136},{-184,-136},{-184,-152.4},{-180.4,-152.4}}, color={0,0,127}));
  connect(pref200.y, tg200.pref)
    annotation (Line(points={{-209.4,-176},{-194,-176},{-194,-171.6},{-180.4,-171.6}}, color={0,0,127}));
  annotation (
    Diagram(coordinateSystem(extent={{-280,-200},{100,100}}), graphics={
        Text(
          extent={{-272,-6},{-234,6}},
          textColor={0,0,255},
          textString="100 MVA"),
        Text(
          extent={{-272,-82},{-234,-70}},
          textColor={0,0,255},
          textString="50 MVA"),
        Text(
          extent={{-272,-158},{-234,-146}},
          textColor={0,0,255},
          textString="200 MVA")}),
    experiment(StopTime=1200, Interval=0.1, Tolerance=1e-06),
    Documentation(info="<html>
<p>The same hydro plant at three ratings, 100, 50 and 200 MVA, at <code>GEN1</code> of
<a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIBPSAT\">SMIBPSAT</a>, whose system base is 100 MVA. Each unit is a
PSAT order 2 (classical) machine with the turbine and governor of type 6,
<a href=\"modelica://OpenIPSL.Electrical.Controls.PSAT.TG.TGTypeVI\">TGTypeVI</a>, its own bus and its own line to
<code>GEN1</code>. The machine and governor data are the same on each unit's own base, and each line has the same
reactance in pu of its unit's rating. The units start from the power flow of <code>SMIBPSAT</code>, its 40 MW at
<code>GEN1</code> shared in proportion to their ratings. Besides the fault of <code>SMIBPSAT</code> (2 s to 2.15 s),
the power reference of every unit steps to 0.6 of its own rating at 10 s.</p>
<h4>Why this test exists</h4>
<p>The three units are one plant drawn at three sizes on one bus, so their mechanical power in pu of their own
rating, <code>p100</code>, <code>p50</code> and <code>p200</code>, must be the same curve. That needs
<code>gnorm</code>: the gate limits, rates and gains are on the system base, as the machine expects, and
<code>gnorm</code> keeps the gate range on the machine base, so the turbine sees the gate as a fraction of the unit's
own range.</p>
<p>Without the modifier <code>gnorm</code>, as before OpenIPSL/OpenIPSL#465, only the 100 MVA unit is right: the
200 MVA unit moves half as fast and stops at about 0.5 of its rating with its gate fully open, and the 50 MVA unit
moves twice as fast.</p>
<p>The units have no power system stabiliser, so the machines carry a damping coefficient of 20, which ends their
swing against the infinite bus within a few seconds. The request stays at 0.6 of the rating because the network
carries no more without a voltage regulator. The governor of the PSAT example is slow (its integral action has a
time constant of about 230 s), hence the 1200 s run.</p>
<h4>What to plot</h4>
<ul>
<li><code>p100</code>, <code>p50</code> and <code>p200</code>: one curve, up to 0.6.</li>
</ul>
</html>"));
end TGTypeVI_ThreeRatings;
