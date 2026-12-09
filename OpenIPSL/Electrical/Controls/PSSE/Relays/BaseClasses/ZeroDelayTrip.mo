within OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses;
type ZeroDelayTrip = enumeration(
    PSSE "As PSS/E: a stage that picks up at an event step of the monitored signal times out and never trips",
    Immediate "The stage trips at the instant it picks up",
    NextStep "The stage trips tStep after it picks up (PSS/E with TB = DELT)")
  "What a relay stage with TP = TB = 0 does when it picks up"
  annotation (Documentation(info="<html>
<p>Choice of what a stage of <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT\">VTGTPAT</a> or <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT\">FRQTPAT</a> with pickup time <code>TP = 0</code> and breaker time <code>TB = 0</code> does when it picks up. Stages with <code>TP &gt; 0</code> or <code>TB &gt; 0</code> are not affected.</p>
<ul>
<li><code>PSSE</code>: as PSS&reg;E 36.2.1. When the stage picks up at an event that steps the monitored signal (a fault applied or cleared, a switching), the stage times out at that instant but the generator is not tripped, and the stage stays timed out for the rest of the simulation. When it picks up between events (the signal crosses a threshold continuously), it trips at once.</li>
<li><code>Immediate</code>: the stage trips at the instant it picks up, at an event or not.</li>
<li><code>NextStep</code>: the stage trips <code>tStep</code> after it picks up, at an event or not: PSS&reg;E's result with <code>TB</code> equal to its time step.</li>
</ul>
</html>"));
