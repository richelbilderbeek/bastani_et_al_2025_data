# Analysis

This is an analysis to understand this work,
as run by [`analysis.R`](analysis.R).

## Grades

At first glance, test 2 ('the practice') is where the treatment has an effect,
whereas test 3 ('the exam') seems to show no difference.

The paper claims:

> Second, on the exam, students in the GPT Base arm perform statistically
> significantly worse than students in the control arm by 17%;
> this negative effect is essentially eradicated in the GPT Tutor arm,
> though we still do not observe a positive effect.

This 17% comes from a regression.

Taking a direct look at the grades, the exam scores look similar:

![Grades](bastani_et_al_2025_grades.svg)

|treatment | test| mean_grade|
|:---------|----:|----------:|
|augmented |    2|      0.669|
|augmented |    3|      0.315|
|control   |    2|      0.284|
|control   |    3|      0.321|
|vanilla   |    2|      0.474|
|vanilla   |    3|      0.287|

However, the raw grades point in the same direction as the paper:
the GPT Base ('vanilla') students score 11% lower on the exam
than the control students (0.287 versus 0.321).
This difference is too noisy to be statistically significant:
exam scores vary a lot between students and between classes.

The main regression comes from
[`main_regressions/main_analysis.R`](main_regressions/main_analysis.R):

```
reg3 <- lm(Part3Tot ~ GPTBase + GPTTutor + gpa_prev +
             teacher + Session + Grader + Year, data = df)
```

This regression is a standard and reasonable model:

- Previous grades (`gpa_prev`) strongly predict the exam score.
  Adding them removes much of the noise
  (R² goes from 0.15 to 0.39 and the standard error roughly halves),
  which makes the effect statistically significant.
  The size of the estimate barely changes.
- Grades differ between teachers, sessions, graders and years,
  and these are not evenly spread over the treatment arms.
  Controlling for them changes the estimate from about -11% to about -19%.

Note that the 17% depends on these choices of controls:

| Model | GPT Base versus control | p |
|---|---|---|
| Raw averages | -10.6% | 0.31 |
| + previous grades | -7.5% | 0.43 |
| + teacher/session/grader/year | -18.8% | 0.15 |
| + both (paper) | -16.8% | 0.015 |

Also, 6 teachers taught only GPT Base students
and 1 teacher taught only control students
(the one with the highest mean exam score).
Because the regression controls for teacher,
these teachers do not contribute to the comparison between the arms.
The 17% therefore rests on comparisons within the teachers who
taught both GPT Base and control students,
leaving out about half of the GPT Base students.

So, the 'there is no effect' story looks plausible, but is not supported:
the raw grades show a smaller, non-significant drop in the same direction,
and the regression, which removes much of the noise,
finds a significant drop of 17%.
