within OpenIPSL.Tests.Controls.PSSE.ES;
model ESST2A "SMIB system to test functionality of ESST2A model"
  extends OpenIPSL.Tests.BaseClasses.SMIB;
  OpenIPSL.Electrical.Machines.PSSE.GENROU gENROU(
    Tpd0=5,
    Tppd0=0.05,
    Tpq0=0.7,
    Tppq0=0.1,
    H=4,
    D=0,
    Xd=1.41,
    Xq=1.35,
    Xpd=0.3,
    Xpq=0.6,
    Xppd=0.2,
    Xppq=0.2,
    Xpp=0.2,
    Xl=0.12,
    S10=0.1,
    S12=0.5,
    M_b=100000000,
    P_0=40000000,
    Q_0=5416582,
    v_0=1,
    angle_0=0.0706207995986839) annotation (Placement(transformation(extent={{-90,-12},{-68,12}})));
  OpenIPSL.Electrical.Controls.PSSE.ES.ESST2A eSST2A(
    T_R=0.01,
    K_A=240,
    T_A=0.01,
    V_RMAX=4.5,
    V_RMIN=-4.5,
    K_E=1,
    T_E=0.5,
    K_F=0.05,
    T_F=0.7,
    K_P=0.7,
    K_I=1,
    K_C=0.03,
    EFD_MAX=5) annotation (Placement(transformation(extent={{-56,-18},{-36,2}})));
  Modelica.Blocks.Sources.Constant minusInf(k=-Modelica.Constants.inf) annotation (Placement(transformation(extent={{-80,-44},{-70,-34}})));
  Modelica.Blocks.Sources.Constant zero(k=0) annotation (Placement(transformation(extent={{-20,-50},{-30,-40}})));
equation
  connect(gENROU.p, eSST2A.Gen_terminal) annotation (Line(points={{-68,0},{-55,0}}, color={0,0,255}));
  connect(eSST2A.Bus, GEN1.p) annotation (Line(points={{-37,0},{-30,0}}, color={0,0,255}));
  connect(gENROU.PMECH0, gENROU.PMECH) annotation (Line(points={{-66.9,6},{-60,6},{-60,20},{-100,20},{-100,7.2},{-92.2,7.2}}, color={0,0,127}));
  connect(gENROU.ETERM, eSST2A.ECOMP) annotation (Line(points={{-66.9,-3.6},{-62,-3.6},{-62,-8},{-57,-8}}, color={0,0,127}));
  connect(gENROU.EFD0, eSST2A.EFD0) annotation (Line(points={{-66.9,-6},{-64,-6},{-64,-12},{-57,-12}}, color={0,0,127}));
  connect(gENROU.XADIFD, eSST2A.XADIFD) annotation (Line(points={{-66.9,-10.8},{-66.9,-24},{-38,-24},{-38,-19}}, color={0,0,127}));
  connect(eSST2A.EFD, gENROU.EFD) annotation (Line(points={{-35,-8},{-32,-8},{-32,-28},{-100,-28},{-100,-7.2},{-92.2,-7.2}}, color={0,0,127}));
  connect(minusInf.y, eSST2A.VUEL) annotation (Line(points={{-69.5,-39},{-50,-39},{-50,-19}}, color={0,0,127}));
  connect(zero.y, eSST2A.VOEL) annotation (Line(points={{-30.5,-45},{-46,-45},{-46,-19}}, color={0,0,127}));
  connect(zero.y, eSST2A.VOTHSG) annotation (Line(points={{-30.5,-45},{-60,-45},{-60,-4},{-57,-4}}, color={0,0,127}));
  annotation (
experiment(StopTime=10),
    Documentation(info="<html>
<p>The PSS/E excitation system <code>Electrical.Controls.PSSE.ES.ESST2A</code> on the machine at bus <code>GEN1</code> of
<a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIB\">SMIB</a>, the network of the library's PSS/E tests, with the fault of
that network at bus <code>FAULT</code> from 2 s to 2.15 s. The machine is the <code>GENROU</code> of
<a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.ES.ESST4B\">Tests.Controls.PSSE.ES.ESST4B</a> and the exciter has the
default data of the model. The limiter inputs <code>VUEL</code> and <code>VOEL</code> and the stabilizer input
<code>VOTHSG</code> are not used.</p>
<h4>Why this test exists</h4>
<p><code>ESST2A</code> had no test of its own (OpenIPSL/OpenIPSL#401). Its PSS/E counterpart is the case
<code>ut_esst2a</code>, the same network and data in PSS/E 36.2.1 (step 0.25 ms). Dymola, OpenModelica and System Modeler
start from the same field voltage (1.32748 pu) and regulator output (1.59802 pu) as PSS/E. Through the fault they differ
from it by at most 5.0e-3 pu in the field voltage, which moves over 2.1 pu, and 6.2e-4 pu in the terminal voltage. These
differences are taken at PSS/E's output points, every 1 ms, at their integration time (the number of steps times 0.25 ms;
the time labels PSS/E writes drift from it by 2.6 ms over 10 s), with 3 ms around each switching instant left out, and with the
Modelica results also stored every 1 ms. A coarser output interval changes them through the interpolation between
stored points near the switching instants, by an amount that depends on the signal and the tool.</p>
<p>The machine base equals the system base here, so the test does not show on which base the exciter reads the machine's
current.</p>
<h4>What to plot</h4>
<p>The field voltage <code>eSST2A.EFD</code>, the regulator output <code>eSST2A.simpleLagLim.y</code>, which reaches its
upper limit of 4.5 pu during the fault and its lower limit of -4.5 pu after it, and the terminal voltage
<code>GEN1.v</code>.</p>
</html>"));
end ESST2A;
