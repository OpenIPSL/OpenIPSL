within OpenIPSL.Tests.Loads.PSAT;
model Mixed_SMIBPSAT
  "Mixed load on SMIBPSAT through a held voltage and angle step, the library twin of the PSAT 2.1.11 unit test ut_load_mixed_smib"
  extends OpenIPSL.Tests.BaseClasses.SMIBPSAT(
    pwLine1(t1=1, t2=1000),
    pwFault(t1=100, t2=100.15),
    GEN1(angle_0=-0.0888235750763825),
    load(v_0=0.934054053633039, angle_0=-0.174206346085027),
    FAULT(v_0=0.963365216917276, angle_0=-0.0841256682871088),
    SHUNT(v_0=0.891700830016752, angle_0=-0.25934468570255),
    infiniteBus(P_0=-310505413.474725, Q_0=-176608391.405522));
  OpenIPSL.Electrical.Machines.PSAT.Order2 machine(
    Sn=100000000,
    Vn=400000,
    V_b=400000,
    v_0=1,
    angle_0=-0.0888235750763825,
    P_0=40000000,
    Q_0=34474303.5393881,
    ra=0.001,
    x1d=0.3,
    M=13,
    D=2) "Classical machine of the unit test's template"
    annotation (Placement(transformation(extent={{-88,-20},{-48,20}})));
  OpenIPSL.Electrical.Loads.PSAT.Mixed mixed(
    V_b=400000,
    v_0=0.891700830016752,
    angle_0=-0.25934468570255,
    P_0=300000000,
    Q_0=100000000,
    Kpf=10,
    alpha=2,
    Tpv=0.5,
    Kqf=10,
    beta=2,
    Tqv=0.5,
    Tfv=0.1,
    Tft=0.1) "Mixed load at bus SHUNT, with the data of the unit test"
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={40,60})));
equation
  connect(machine.p, GEN1.p)
    annotation (Line(points={{-48,0},{-30,0}}, color={0,0,255}));
  connect(machine.pm0, machine.pm) annotation (Line(points={{-84,-22},{-84,-28},{-100,-28},{-100,-10},{-92,-10}},
        color={0,0,127}));
  connect(machine.vf0, machine.vf) annotation (Line(points={{-84,22},{-84,28},{-100,28},{-100,10},{-92,10}},
        color={0,0,127}));
  connect(mixed.p, SHUNT.p)
    annotation (Line(points={{40,50},{40,30}}, color={0,0,255}));
  annotation (experiment(StopTime=10, Tolerance=1e-06),
    Documentation(info="<html>
<p>The PSAT mixed load, <a href=\"modelica://OpenIPSL.Electrical.Loads.PSAT.Mixed\">Electrical.Loads.PSAT.Mixed</a>,
at bus <code>SHUNT</code> of <a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIBPSAT\">SMIBPSAT</a>, a classical
machine at <code>GEN1</code>. The load takes 3 pu and 1 pu at the power flow, with voltage exponents of 2, voltage
derivative coefficients <code>Tpv = Tqv = 0.5</code> s, frequency coefficients <code>Kpf = Kqf = 10</code> and filter
time constants <code>Tfv = Tft = 0.1</code> s. One disturbance: the line from <code>LOAD</code> to <code>SHUNT</code>
(<code>pwLine1</code>) opens at 1 s and stays open, so the voltage of <code>SHUNT</code> falls by about 0.05 pu and its
angle by about 0.063 rad, part at once and the rest within about 0.5 s. The fault of <code>SMIBPSAT</code> is moved past
the end of the run.</p>
<h4>Why this test exists</h4>
<p>It is the library twin of the PSAT 2.1.11 unit test <code>ut_load_mixed_smib</code>: the same network, operating
point, machine, load and disturbance, so its trajectories can be compared with PSAT's directly. The step is held and
moves both the magnitude and the angle of the bus voltage, so that the two dynamic terms of the load show: the voltage
derivative term through the filter state <code>x</code>, and the frequency term through <code>deltaw</code>, which a
fault next to the infinite bus hardly moves. The frequency term is small here (below 0.01 pu) and shows in the load's
power, not in the bus voltages: compare <code>mixed.P</code> and <code>mixed.Q</code> to see it. Added by OpenIPSL/OpenIPSL#556, with the initial equations that start both
filters at rest.</p>
<h4>What to plot</h4>
<ul>
<li><code>mixed.P</code> and <code>mixed.Q</code>: 3 pu and 1 pu until 1 s; at the step the voltage derivative term
pulls <code>P</code> down by about 0.39 pu and the frequency term by about 0.008 pu, and both decay with
<code>Tfv</code> and <code>Tft</code> until <code>P</code> is the constant impedance part at the new voltage, about
2.67 pu.</li>
<li><code>mixed.deltaw</code>: 0 until 1 s, then a pulse of about -0.0008 pu that decays with <code>Tft</code>.</li>
<li><code>mixed.x</code>: <code>-v_0/Tfv</code> until 1 s, then it follows <code>-SHUNT.v/Tfv</code> with
<code>Tfv</code>.</li>
<li><code>SHUNT.v</code> and <code>SHUNT.angle</code>: the step at 1 s, from 0.892 pu to 0.841 pu.</li>
</ul>
</html>"));
end Mixed_SMIBPSAT;
