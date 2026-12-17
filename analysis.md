# Analysis

This is an analysis to understand this work,
as run by [`analysis.R`](analysis.R).

## Grades

In the paper, test 2 ('the practice') is where the treatment is active,
where test 3 ('the exam') is without any difference.

The paper claims:

> Second, on the exam, students in the GPT Base arm perform statistically
> significantly worse than students in the control arm by 17%;
> this negative effect is essentially eradicated in the GPT Tutor arm,
> though we still do not observe a positive effect.

Where does this 17% come from?

When I take a look at the grades (inclding honors),
I find no differences for test 3:

|treatment | test| mean_grade|
|:---------|----:|----------:|
|augmented |    2|      0.675|
|augmented |    3|      0.351|
|control   |    2|      0.316|
|control   |    3|      0.348|
|vanilla   |    2|      0.495|
|vanilla   |    3|      0.338|

![Grades](bastani_et_al_2025_grades.svg)

When I remove the honors,
the difference still looks small to me:

|treatment | test| mean_grade|
|:---------|----:|----------:|
|augmented |    2|      0.669|
|augmented |    3|      0.315|
|control   |    2|      0.284|
|control   |    3|      0.321|
|vanilla   |    2|      0.474|
|vanilla   |    3|      0.287|


![Grades, exluding honors](bastani_et_al_2025_grades_honors_excluded.svg)
