within OpenIPSL.Tests.Loads.PSAT;
model ExponentialRecovery_SMIBPSAT
  "Exponential recovery load on SMIBPSAT, recovering from a held voltage step: the library twin of the PSAT 2.1.11 unit test ut_load_exponentialrecovery_smib"
  extends OpenIPSL.Tests.Buses.Base.SMIBPSATNoFault(
    pwLine2(t1=1),
    infiniteBus(P_0=-110066672.114247, Q_0=-41647914.0509985),
    load(v_0=0.979489885815757, angle_0=-0.0612653190733796),
    GEN1(angle_0=0.0203812169388644),
    FAULT(v_0=0.989280660631385, angle_0=-0.0303151656614209),
    SHUNT(v_0=0.972262027805962, angle_0=-0.0822442226200544));
  OpenIPSL.Electrical.Machines.PSAT.Order2 machine(
    Sn=100000000,
    Vn=400000,
    V_b=400000,
    ra=0.001,
    x1d=0.3,
    M=13,
    D=2,
    v_0=1,
    angle_0=0.0203812169388644,
    P_0=40000000,
    Q_0=11686508.7984163) "PSAT's classical machine at GEN1, constant field voltage and mechanical power"
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  OpenIPSL.Electrical.Loads.PSAT.ExponentialRecovery expRecovery(
    V_b=400000,
    v_0=0.972262027805962,
    angle_0=-0.0822442226200544,
    P_0=100000000,
    Q_0=30000000,
    Tp=10,
    Tq=10,
    alpha_s=0,
    alpha_t=2,
    beta_s=0,
    beta_t=2) "The load under test at SHUNT: back to constant power in steady state, a constant impedance right after a voltage step"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=180, origin={40,60})));
equation
  connect(machine.p, GEN1.p)
    annotation (Line(points={{-59,0},{-30,0}}, color={0,0,255}));
  connect(machine.vf0, machine.vf)
    annotation (Line(points={{-78,11},{-78,16},{-86,16},{-86,5},{-82,5}}, color={0,0,127}));
  connect(machine.pm0, machine.pm)
    annotation (Line(points={{-78,-11},{-78,-16},{-86,-16},{-86,-5},{-82,-5}}, color={0,0,127}));
  connect(expRecovery.p, SHUNT.p)
    annotation (Line(points={{40,50},{40,48},{48,48},{48,30},{40,30}}, color={0,0,255}));
  annotation (experiment(StopTime=60, Interval=0.01, Tolerance=1e-06),
    Documentation(info="<html>
<p>The exponential recovery load, <a href=\"modelica://OpenIPSL.Electrical.Loads.PSAT.ExponentialRecovery\">Electrical.Loads.PSAT.ExponentialRecovery</a>,
at bus <code>SHUNT</code> of <a href=\"modelica://OpenIPSL.Tests.Buses.Base.SMIBPSATNoFault\">Base.SMIBPSATNoFault</a>, the
network of <a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIBPSAT\">SMIBPSAT</a> without its fault, with PSAT's
classical machine at <code>GEN1</code>. The load draws 1 pu and 0.3 pu at the power-flow voltage, and the buses
start on the power flow solution with it (PSAT 2.1.11). One disturbance: the line from <code>SHUNT</code> to
<code>GEN2</code> (<code>pwLine2</code>) opens at 1 s and stays open, so the load is fed through <code>LOAD</code>
alone and its voltage steps down by about 0.08 pu.</p>
<p>With <code>alpha_t = beta_t = 2</code> the load is a constant impedance right after the step; with
<code>alpha_s = beta_s = 0</code> it returns to constant power, its recovery states taking it there with the time
constants <code>Tp = Tq = 10</code> s.</p>
<h4>Why this test exists</h4>
<p>It shows the load's recovery, which the shorter time constants and the fault of
<a href=\"modelica://OpenIPSL.Tests.Loads.PSAT.LoadTestExpRecovery\">LoadTestExpRecovery</a> hide. It is the library
twin of the PSAT 2.1.11 unit test <code>ut_load_exponentialrecovery_smib</code>: the same network, operating point and
disturbance, so its trajectories can be compared with PSAT's directly. Added by OpenIPSL/OpenIPSL#557.</p>
<h4>What to plot</h4>
<ul>
<li><code>expRecovery.P</code>: 1 pu before the step, 0.84 pu right after it, back to 0.998 pu at 60 s.</li>
<li><code>expRecovery.Q</code>: 0.3 pu, 0.25 pu right after the step, back to 0.299 pu at 60 s.</li>
<li><code>expRecovery.pt</code> and <code>expRecovery.ps</code>: the transient and the steady-state active power; <code>P</code>
starts on <code>pt</code> at the step and moves towards <code>ps</code>, 1 pu throughout, as the load recovers.</li>
<li><code>SHUNT.v</code>: 0.972 pu, 0.889 pu right after the step, 0.859 pu at 60 s as the recovering load
pulls it down.</li>
</ul>
</html>"));
end ExponentialRecovery_SMIBPSAT;
