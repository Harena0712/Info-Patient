package patient.dto;

public class OrdonnanceMedicamentDTO {

    private Integer id;
    private Integer idMedicament;
    private String libelleMedicament;
    private Integer doseMatin;
    private Integer doseMidi;
    private Integer doseSoir;
    private Integer dureeJours;

    public OrdonnanceMedicamentDTO() {}

    public Integer getId() {
        return id;
    }
    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getIdMedicament() {
        return idMedicament;
    }
    public void setIdMedicament(Integer idMedicament) {
        this.idMedicament = idMedicament;
    }

    public String getLibelleMedicament() {
        return libelleMedicament;
    }
    public void setLibelleMedicament(String libelleMedicament) {
        this.libelleMedicament = libelleMedicament;
    }

    public Integer getDoseMatin() {
        return doseMatin;
    }
    public void setDoseMatin(Integer doseMatin) {
        this.doseMatin = doseMatin;
    }

    public Integer getDoseMidi() {
        return doseMidi;
    }
    public void setDoseMidi(Integer doseMidi) {
        this.doseMidi = doseMidi;
    }

    public Integer getDoseSoir() {
        return doseSoir;
    }
    public void setDoseSoir(Integer doseSoir) {
        this.doseSoir = doseSoir;
    }

    public Integer getDureeJours() {
        return dureeJours;
    }
    public void setDureeJours(Integer dureeJours) {
        this.dureeJours = dureeJours;
    }
}
