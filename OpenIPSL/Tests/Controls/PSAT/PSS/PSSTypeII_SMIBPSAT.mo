within OpenIPSL.Tests.Controls.PSAT.PSS;
model PSSTypeII_SMIBPSAT
  "PSSTypeII with the rotor speed as its input, an AVR type II and an order 4 machine on SMIBPSAT, the library twin of the PSAT 2.1.11 unit test ut_pss_type2"
  extends OpenIPSL.Tests.BaseClasses.SMIBPSAT(pwLine1(t1=6, t2=8));
  OpenIPSL.Electrical.Machines.PSAT.Order4 machine(
    Sn=100000000,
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
    T1q0=0.4) annotation (Placement(transformation(extent={{-88,-20},{-48,20}})));
  OpenIPSL.Electrical.Controls.PSAT.AVR.AVRTypeII avr(
    vrmax=7.32,
    vrmin=-7.32,
    Ka=200,
    Ta=0.02,
    Kf=0.002,
    Tf=1,
    Ke=1,
    Te=0.2,
    Tr=0.001,
    Ae=0.0006,
    Be=0.9,
    v0=1) annotation (Placement(transformation(extent={{-82,30},{-58,54}})));
  OpenIPSL.Electrical.Controls.PSAT.PSS.PSSTypeII pss(
    vsmax=0.1,
    vsmin=-0.1,
    Kw=9.5,
    Tw=1.41,
    T1=0.15,
    T2=0.03,
    T3=0.2,
    T4=0.05) annotation (Placement(transformation(extent={{-140,40},{-124,56}})));
  Modelica.Blocks.Math.Add vrefSum "Voltage reference of the AVR: its initial value plus the stabilizer signal"
    annotation (Placement(transformation(extent={{-110,44},{-98,56}})));
equation
  connect(machine.p, GEN1.p)
    annotation (Line(points={{-48,0},{-30,0}}, color={0,0,255}));
  connect(machine.v, avr.v) annotation (Line(points={{-46,6},{-40,6},{-40,26},{-92,26},{-92,35.04},{-84.4,35.04}},
        color={0,0,127}));
  connect(avr.vf, machine.vf) annotation (Line(points={{-56.8,42},{-50,42},{-50,24},{-96,24},{-96,10},{-92,10}},
        color={0,0,127}));
  connect(machine.vf0, avr.vf0) annotation (Line(points={{-84,22},{-84,26},{-70,26},{-70,27.84}}, color={0,0,127}));
  connect(avr.vref0, vrefSum.u1) annotation (Line(points={{-70,55.2},{-70,64},{-116,64},{-116,53.6},{-111.2,53.6}},
        color={0,0,127}));
  connect(pss.vs, vrefSum.u2) annotation (Line(points={{-123.2,48},{-118,48},{-118,46.4},{-111.2,46.4}},
        color={0,0,127}));
  connect(vrefSum.y, avr.vref) annotation (Line(points={{-97.4,50},{-92,50},{-92,48.96},{-84.4,48.96}},
        color={0,0,127}));
  connect(machine.w, pss.vSI) annotation (Line(points={{-46,18},{-36,18},{-36,72},{-148,72},{-148,48},{-141.6,48}},
        color={0,0,127}));
  connect(machine.pm0, machine.pm) annotation (Line(points={{-84,-22},{-84,-28},{-100,-28},{-100,-10},{-92,-10}},
        color={0,0,127}));
  annotation (Diagram(coordinateSystem(extent={{-160,-100},{100,100}})),
    experiment(StopTime=10, Tolerance=1e-06),
    Documentation(info="<html>
<p>The PSAT type II stabilizer, <code>Electrical.Controls.PSAT.PSS.PSSTypeII</code>, with the rotor speed as its
input, in the loop of a PSAT type II AVR on a fourth-order machine at <code>GEN1</code> of
<a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIBPSAT\">SMIBPSAT</a>. The stabilizer's output is added to the
initial value of the AVR's voltage reference. Two disturbances: the fault of <code>SMIBPSAT</code> at bus
<code>FAULT</code> from 2 s to 2.15 s, and the line from <code>LOAD</code> to <code>SHUNT</code>
(<code>pwLine1</code>) opened at 6 s and closed again at 8 s.</p>
<p>What to plot: the stabilizer's output <code>pss.vs</code>, the rotor speed <code>machine.w</code>, the field
voltage <code>machine.vf</code> and the terminal voltage <code>machine.v</code>. Compared with PSAT 2.1.11 in
Dymola, OpenModelica and System Modeler, the largest difference of <code>pss.vs</code> is 3.1e-5 pu and of
<code>machine.v</code> 4.3e-5 pu, measured as the distance to PSAT's trajectory after allowing a shift of up to
20 ms in time, on a 10 ms grid, with PSAT integrating at its fixed step of 2 ms. The stabilizer stays inside its limits of &plusmn;0.1 pu: its output goes from -0.059 pu to 0.053 pu.</p>
<h4>Why this test exists</h4>
<p>It is the library twin of the PSAT 2.1.11 unit test <code>ut_pss_type2</code>: the same network, operating point,
machine, regulator, stabilizer and disturbances, so its trajectories can be compared with PSAT's directly. Until this
test, <code>PSSTypeII</code> had no test in the library. It was added in OpenIPSL pull request #564.</p>
</html>"));
end PSSTypeII_SMIBPSAT;
