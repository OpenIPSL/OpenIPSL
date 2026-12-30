within OpenIPSL.Examples.LinearizationWithDelays.Functions;
function indexOf "Position of a name in a vector of names"
  extends Modelica.Icons.Function;
  input String names[:] "Names";
  input String name "Name to find";
  output Integer index "Position of name in names";
algorithm
  index := 0;
  for i in 1:size(names, 1) loop
    if Modelica.Utilities.Strings.isEqual(names[i], name) then
      index := i;
    end if;
  end for;
  assert(index > 0, "The name " + name + " is not one of the names given.");
  annotation (Documentation(info="<html>
<p>
Returns the position of <code>name</code> in <code>names</code>. Used to pick the outputs of a linear model by name:
the tools do not order the outputs of a linearized model in the same way (Dymola keeps the order of their declaration,
OpenModelica 1.27 sorts them by name).
</p>
</html>"));
end indexOf;
