within OpenIPSL.Tests.Branches.PSAT;
model ULTC_VoltageControlLimits "Under-load tap changer whose tap ratio reaches both limits and leaves them again"
  extends Modelica.Icons.Example;
  inner OpenIPSL.Electrical.SystemBase SysData
    annotation (Placement(transformation(extent={{-100,80},{-40,100}})));
  Modelica.Blocks.Sources.TimeTable voltage(table=[0,1; 1,1; 1,1.1; 40,1.1; 40,0.9; 80,0.9; 80,1; 100,1])
    "Voltage of the source, in per unit" annotation (Placement(transformation(extent={{-100,10},{-80,30}})));
  Modelica.Blocks.Sources.Constant zero(k=0) annotation (Placement(transformation(extent={{-100,-30},{-80,-10}})));
  OpenIPSL.Electrical.Sources.VoltageSourceReImInput source
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  OpenIPSL.Electrical.Buses.Bus B1(V_b=400000) annotation (Placement(transformation(extent={{-30,-10},{-10,10}})));
  OpenIPSL.Electrical.Branches.PSAT.ULTC_VoltageControl uLTC(
    v_0=1,
    m0=1,
    m_max=1.05,
    m_min=0.95) annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  OpenIPSL.Electrical.Buses.Bus B2(V_b=100000) annotation (Placement(transformation(extent={{30,-10},{50,10}})));
  OpenIPSL.Electrical.Loads.PSAT.VoltageDependent load(
    V_b=100000,
    P_0=8000000,
    Q_0=2000000,
    alphap=2,
    alphaq=2) annotation (Placement(transformation(extent={{60,-40},{80,-20}})));
equation
  connect(voltage.y, source.vRe) annotation (Line(points={{-79,20},{-70,20},{-70,4},{-62,4}}, color={0,0,127}));
  connect(zero.y, source.vIm) annotation (Line(points={{-79,-20},{-70,-20},{-70,-4},{-62,-4}}, color={0,0,127}));
  connect(source.p, B1.p) annotation (Line(points={{-39,0},{-20,0}}, color={0,0,255}));
  connect(B1.p, uLTC.p) annotation (Line(points={{-20,0},{-1,0}}, color={0,0,255}));
  connect(uLTC.n, B2.p) annotation (Line(points={{21,0},{40,0}}, color={0,0,255}));
  connect(B2.p, load.p) annotation (Line(points={{40,0},{70,0},{70,-20}}, color={0,0,255}));
  annotation (
    experiment(StopTime=100, Interval=0.02, Tolerance=1e-6),
    Documentation(info="<html>
<p>
Simulate for 100 seconds.
</p>
<p>
Variables of interest:
</p>
<ul>
<li><code>uLTC.m</code></li>
<li><code>B2.v</code></li>
</ul>
<p>
The source voltage steps to 1.1 pu at 1 s, to 0.9 pu at 40 s and back to 1 pu at 80 s. The tap ratio <code>m</code> rises to its upper limit
1.05 and stays there, falls to its lower limit 0.95 and stays there, and leaves each limit as soon as the voltage at bus
<code>B2</code> asks for it.
</p>
</html>"));
end ULTC_VoltageControlLimits;
