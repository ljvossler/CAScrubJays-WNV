# Get WNV-VIP list (needs some cleaning, etc)

import pandas as pd

with open('temp_inter_wnv_may2020', 'r') as f:
    wnv_vips = [x.strip() for x in f.readlines()]

# Some lines are space separated, fix this
cleaned_wnv_vips = []
for line in wnv_vips:
    if ' ' in line:
        cleaned_wnv_vips.append('\t'.join(line.split()))
    else:
        cleaned_wnv_vips.append(line)

with open('temp_inter_wnv_may2020.cleaned', 'w') as f:
    f.writelines([x + '\n' for x in cleaned_wnv_vips])

# Now make a file containing just WNV VIPs
wnv_vip_df = pd.read_csv('temp_inter_wnv_may2020.cleaned', sep='\t', header=None)
wnv_vip_df_small = wnv_vip_df[wnv_vip_df[1] == 'yes']

with open('wnv_vip_list.txt', 'w') as f:
    f.writelines([x + '\n' for x in list(wnv_vip_df_small[0])])