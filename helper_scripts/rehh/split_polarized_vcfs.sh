#!/bin/bash

# Copy this script and run interactively
# After polarizing VCF (2_annotate_VCF_AA.py), split it by BOTH population AND chromosome for per-chromosome iHS calculation (3_ihs_calculation.r)

source ../../params_base.sh

PRE_SAMPLES=${OUTDIR}/referencelists/post_sampleids.txt
POST_SAMPLES=${OUTDIR}/referencelists/post_sampleids.txt

POLAR_VCF=/path/to/polarized/vcf.gz

for chr in $(cat ${OUTDIR}/referencelists/SCAFFOLDS.txt); do
echo ${chr}
bcftools view -r ${chr} -S ${PRE_SAMPLES} -o ${OUTDIR}/datafiles/rephased_vcf/polarized/post/post_${chr}_polarized.vcf.gz ${POLAR_VCF}
bcftools view -r ${chr} -S ${POST_SAMPLES} -o ${OUTDIR}/datafiles/rephased_vcf/polarized/pre/pre_${chr}_polarized.vcf.gz ${POLAR_VCF}
bcftools index ${OUTDIR}/datafiles/rephased_vcf/polarized/post/post_${chr}_polarized.vcf.gz
bcftools index ${OUTDIR}/datafiles/rephased_vcf/polarized/pre/pre_${chr}_polarized.vcf.gz
done
