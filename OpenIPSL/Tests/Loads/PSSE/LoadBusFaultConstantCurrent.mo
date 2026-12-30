within OpenIPSL.Tests.Loads.PSSE;
model LoadBusFaultConstantCurrent "Bolted fault at the load bus: constant current"
  extends LoadBusFault(constantLoad(a=Complex(1, 1), b=Complex(0, 0)));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p><a href=\"modelica://OpenIPSL.Tests.Loads.PSSE.LoadBusFault\">LoadBusFault</a> with the whole load as constant current, the
part that the characteristic reduces below 0.5 pu.</p>
</html>"));
end LoadBusFaultConstantCurrent;
