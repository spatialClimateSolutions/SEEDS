# This script performs a sequential, multi-stage sampling of residential buildings
# based on their proximity to electrical substations and a calculated probability score.
# The goal is to create three distinct samples:
# 1. 'late' phase: Buildings within late-stage substations with a probability > 0.5.
# 2. 'early' phase: Buildings within early-stage substations with a probability > 0.5,
#    excluding those already considered in the 'late' phase.
# 3. 'probability': A random sample of remaining buildings with a high probability > 0.9.


# data
load("./data/queue/residential.RData") # Loads data, points_with_values


# Define a function to perform weighted spatial sampling of buildings within substation zones.
# 'dat' refers to the substation zone data (polygons).
# 'building' refers to the residential building data (points).
samp <- function(dat, building){
  
  # Calculate 'tp', the total count of all projects across all substation classes in the input data.
  tp <- dat %>%
    st_drop_geometry() %>% # Remove spatial column for faster non-spatial computation
    group_by(class) %>%
    summarise(sum = sum(count)) %>%
    pull(sum) # Extract the sum as a vector
  
  # Determine 'num', a multiplier for sampling. The goal is to sample a total of ~120,000 points.
  # This number is divided by the total project count ('tp') to get a per-project sample rate.
  # It's rounded to the nearest 10.
  num <- round(120000/tp,-1)
  
  # Get a unique list of states present in the substation data.
  st <- dat$state %>% unique()
  
  # Initialize an empty dataframe to store the results from all states.
  sampled_points <- data.frame()
  
  # Loop through each state to process the data state by state.
  for(i in 1:length(st)){
    
    # Filter the building data for the current state. 'clip' is the unique building ID.
    re <- building %>%
      filter(state == st[i])
    
    # Filter the substation zone data for the current state. 'id' is the unique zone ID.
    da <- dat %>%
      filter(state == st[i])
    
    # If there are no substation zones in the current state, skip to the next iteration.
    if(nrow(da) == 0){
      next
    }
    
    # Perform a spatial join.
    joined <- re %>%
      st_join(da %>%
                dplyr::select(-state), # Drop state from zones to avoid redundant columns
              join = st_intersects, left = F)
    
    # Calculate the desired sample size for each individual substation zone.
    sample_sizes <- joined %>%
      st_drop_geometry() %>%
      group_by(id, class) %>% # Group by substation zone ID and its class
      summarise(size = min(n(), num*count), .groups = "drop")
    
    # Perform the weighted sampling.
    sampled_point <- joined %>%
      st_drop_geometry() %>%
      # Group by the substation zone identifier ('id').
      group_by(id) %>%
      # 'nest()' collapses all other columns into a single list-column named 'data'.
      nest() %>%
      # Join the calculated sample sizes to this nested tibble.
      left_join(sample_sizes, by = "id") %>%
      # For each zone, it applies slice_sample to the nested building data.
      mutate(sampled_data = map2(data, size, ~ slice_sample(.x,
                                                            n = .y, # '.y' is the sample size for this group
                                                            weight_by = focal_mean, # Weight sampling by the probability score
                                                            replace = FALSE))) %>% 
      dplyr::select(id, sampled_data) %>%
      unnest(sampled_data) %>%
      dplyr::select(clip,code,state,class)
    
    sampled_points <- sampled_point %>%
      rbind(sampled_points)
  }
  
  
  # This keeps the first occurrence of each unique building ('clip').
  sampled_points <- sampled_points %>%
    distinct(clip , .keep_all = TRUE)
  
  # Return the final dataframe of sampled points.
  return(sampled_points)
}


# probability ('focal_mean') greater than 0.5.
res50 <- points_with_values %>%
  filter(focal_mean > 0.5)


# substation data for the 'late' phase zones.
dat_late <- data %>%
  filter(class == "late")

l_dat <- samp(dat = dat_late, building = res50)


# all buildings from res50 that are inside late zone.
res50_substract_late <- res50[dat_late,]

# !late zone buildings.
res50_early <- res50 %>%
  filter(!clip %in% res50_substract_late$clip)

# early substations.
dat_early <- data %>%
  filter(class == "early")

e_dat <- samp(dat = dat_early, building = res50_early)


# all buildings from res50_early that are inside early zone.
early_substract <- res50_early[dat_early,]

# rest buildings
res90 <- res50_early %>%
  filter(!clip %in% early_substract$clip) %>%
  filter(focal_mean > 0.9)

# random sample of 75,000 buildings.
sample_3 <- res90[sample(nrow(res90), 75000),] %>%
  st_drop_geometry() %>% # Drop spatial data
  dplyr::select(clip,code,state) %>% # Select relevant columns
  mutate(class = "probability") # Assign a new class label for this sample set


save(l_dat,e_dat,sample_3, file = "queue_sample.RData")
load("queue_sample.RData")

write_csv(l_dat[sample(nrow(l_dat), 75000),] %>% 
            dplyr::select(-id), file = "./data/queue/que_late.csv") # is is substation ID, for late and early phases
write_csv(e_dat[sample(nrow(e_dat), 75000),] %>% 
            dplyr::select(-id), file = "./data/queue/que_early.csv") # is is substation ID, for late and early phases
write_csv(sample_3 %>% 
            dplyr::select(clip,code,state,class), file = "./data/queue/que_prob.csv") # for probabilty surface based