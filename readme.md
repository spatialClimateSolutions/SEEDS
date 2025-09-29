## Sampling Methodology

The sampling strategy is designed to select representative residential buildings near potential solar project sites, categorized by their development phase ('late', 'early', and 'probability'). The methodology leverages a probability surface, where each pixel has a prediction score indicating the likelihood of project development.

The general approach involves several key steps:
1.  **Score Assignment**: The probability surface is analyzed to determine an average prediction score. These scores are spatially joined to residential building locations, assigning a probability score to each home. This method ensures that homes near likely project sites, not just those directly on a potential property, are represented.
2.  **Weighted Sampling**: The assigned scores are used as weights in a random sampling process, giving homes in higher-probability areas a greater chance of being selected.
3.  **Sequential Exclusion**: A hierarchical, multi-stage sampling process is used to create distinct, non-overlapping sample sets for each phase.

---

### Multi-Stage Sampling Process

The sampling is conducted in three sequential stages. Each stage draws from a progressively smaller pool of buildings, ensuring that no single building is selected more than once across the different phases.

#### Stage 1: 'Late' Phase Sampling
* **Sample Pool**: All buildings located within the boundaries of designated 'late-stage' project zones.
* **Criteria**: Buildings must have an associated probability score greater than 0.5.
* **Action**: A weighted random sample is drawn from this pool to meet the target sample size.
* **Exclusion for Next Stage**: After this stage, **all buildings** located within the 'late-stage' zones are permanently removed from the overall sampling pool, regardless of whether they were selected. This geographic area is now fully excluded from subsequent stages.

#### Stage 2: 'Early' Phase Sampling
* **Sample Pool**: All buildings located within the boundaries of 'early-stage' project zones. This pool naturally excludes buildings from the 'late-stage' zones, which were removed in the previous step.
* **Criteria**: Buildings must have an associated probability score greater than 0.5.
* **Action**: A weighted random sample is drawn from this pool.
* **Exclusion for Next Stage**: Only the **specific buildings that were selected** in this stage are removed from the sampling pool for the final stage. Unsampled buildings within the 'early-stage' zones remain eligible for the next stage if they meet its criteria.

#### Stage 3: 'High-Probability' Remainder Sampling
* **Sample Pool**: This pool consists of all remaining buildings in the dataset after the exclusions from the previous stages. Specifically, the pool is defined as:
    * All buildings outside of any 'late-stage' zone.
    * All buildings within an 'early-stage' zone that were *not* selected during Stage 2.
* **Criteria**: Buildings must have a high associated probability score, greater than 0.9 (a more stringent threshold).
* **Action**: A random sample is drawn from this final, filtered pool.

This sequential and hierarchical process guarantees three mutually exclusive sample sets, with the 'late' phase having the highest sampling priority.