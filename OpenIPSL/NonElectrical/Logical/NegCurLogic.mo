within OpenIPSL.NonElectrical.Logical;
model NegCurLogic "Negative current logic block"
  Modelica.Blocks.Interfaces.RealInput Vd(start=nstartvalue) annotation (
      Placement(transformation(extent={{-140,40},{-100,80}})));
  Modelica.Blocks.Interfaces.RealOutput Efd(start=nstartvalue) annotation (
      Placement(transformation(extent={{100,-10},{120,10}})));
  Modelica.Blocks.Interfaces.RealInput XadIfd(start=nstartvalue) annotation (
      Placement(transformation(extent={{-140,-80},{-100,-40}})));
  parameter Real RC_rfd "Ratio of crowbar to field circuit resistance; 0: the exciter can carry negative field current";
  parameter Real nstartvalue "Start value of the inputs and the output";
  Real Crowbar_V "Field voltage across the crowbar resistance";
equation
  Crowbar_V = -RC_rfd*XadIfd;
  Efd = if RC_rfd > 0 and XadIfd < 0 then max(Crowbar_V, Vd) else Vd
    "With a crowbar and negative field current, the larger of the crowbar and the regulator voltage";
  annotation (
    Icon(graphics={Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),Text(
          extent={{-80,80},{80,-80}},
          textColor={0,0,255},
          textString="Negative Current Logic"),
                                    Text(
          extent={{-150,150},{150,110}},
          textColor={0,0,255},
          textString="%name")}),
    Documentation(info="<html>
<p>
Field voltage of a static exciter when the field current turns negative, for example while the machine slips a pole.
<code>Vd</code> is the voltage of the regulator, <code>XadIfd</code> the field current and <code>RC_rfd</code> the ratio
of the crowbar resistance to the field circuit resistance.
</p>
<ul>
<li><code>RC_rfd = 0</code>: the exciter can carry negative field current, and <code>Efd = Vd</code> always.</li>
<li><code>RC_rfd &gt; 0</code> (typically 10): while <code>XadIfd &lt; 0</code>, <code>Efd</code> is the larger of the
crowbar voltage <code>-RC_rfd*XadIfd</code> and <code>Vd</code>; otherwise <code>Efd = Vd</code>.</li>
</ul>
<p>
The PSS/E Model Library (sections EXNI and SCRX) gives the meaning of the ratio and draws this logic as a block without
its equations. The maximum in the second rule was found from the response of PSS/E 36.2.1. The tests
<a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.ES.EXNINegativeCurrent\">EXNINegativeCurrent</a> and
<a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.ES.SCRXNegativeCurrent\">SCRXNegativeCurrent</a> show the
second and the first rule.
</p>
<p>
With <code>RC_rfd &gt; 0</code> and <code>Vd &lt; 0</code>, <code>Efd</code> jumps when the field current crosses zero. The
current can then stay at zero while <code>Efd</code> switches between the two voltages, and the simulation is slow.
</p>
</html>", revisions="<html>
<p>2026-12-28: the field voltage with negative field current as in PSS/E 36.2.1. Before, <code>Efd</code> was the crowbar
voltage as long as the field current was negative, also when it was below <code>Vd</code>, and zero for
<code>abs(RC_rfd) &lt; Modelica.Constants.eps</code>, so also for <code>RC_rfd = 0</code>.</p>
</html>"));
end NegCurLogic;
