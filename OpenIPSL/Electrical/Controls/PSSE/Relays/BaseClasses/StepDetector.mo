within OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses;
block StepDetector "Fast tracker of a signal: its value just before an event"
  parameter Modelica.Units.SI.Time Tj(min=1e-6) = 1e-4 "Time constant of the fast tracker of the input";
  Modelica.Blocks.Interfaces.RealInput u "Monitored signal"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealOutput y "Fast tracker of the input: its value just before an event"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
initial equation
  y = u;
equation
  der(y) = (u - y)/Tj;
  annotation (Icon(graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,255}),
        Line(points={{-70,-40},{0,-40},{0,40},{70,40}}, color={0,0,255})}),
    Documentation(info="<html>
<p>A first-order tracker <code>y</code> of the input <code>u</code> with time constant <code>Tj</code>. The tracker is a state and does not move at an event, so at an event that steps <code>u</code>, <code>y</code> is the value of <code>u</code> just before the event; it then follows the new value within a few <code>Tj</code> (to 1 % of the step in <code>4.6*Tj</code>, 0.46 ms with the default). Between events <code>y</code> lags <code>u</code> by about <code>Tj</code> times its rate.</p>
<p><a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT\">VTGTPAT</a> and <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT\">FRQTPAT</a> read <code>y</code> when a stage with <code>TP = TB = 0</code> picks up and <code>zeroDelayTrip = PSSE</code> (<a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses.ZeroDelayTrip\">ZeroDelayTrip</a>): if the signal was still inside the stage's bounds by more than the relay's <code>dVStep</code> or <code>dfStep</code> just before, the pickup is a step at an event. Since <code>y</code> is a state, this decision does not depend on what the trip itself does to the signal within the event. The block generates no event.</p>
</html>"));
end StepDetector;
