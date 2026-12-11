package patient.dto;

import java.math.BigDecimal;
import java.util.List;

public class OrdonnanceDTO {

    private Integer id;
    private Integer idConsultation;
    private String dateHeure;
    private Integer idPatient;
    private String nomPatient;
    private String prenomPatient;
    private Integer idDocteur;
    private String nomDocteur;
    private Integer idEmplacement;
    private String emplacement;
    private BigDecimal temperature;
    private BigDecimal poids;
    private Integer pulsation;
    private Integer tensionSystolique;
    private Integer tensionDiastolique;
    private List<OrdonnanceMedicamentDTO> medicaments;

    public OrdonnanceDTO() {}

    public Integer getId() {
        return id;
    }
    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getIdConsultation() {
        return idConsultation;
    }
    public void setIdConsultation(Integer idConsultation) {
        this.idConsultation = idConsultation;
    }

    public String getDateHeure() {
        return dateHeure;
    }
    public void setDateHeure(String dateHeure) {
        this.dateHeure = dateHeure;
    }

    public Integer getIdPatient() {
        return idPatient;
    }
    public void setIdPatient(Integer idPatient) {
        this.idPatient = idPatient;
    }

    public String getNomPatient() {
        return nomPatient;
    }
    public void setNomPatient(String nomPatient) {
        this.nomPatient = nomPatient;
    }

    public String getPrenomPatient() {
        return prenomPatient;
    }
    public void setPrenomPatient(String prenomPatient) {
        this.prenomPatient = prenomPatient;
    }

    public Integer getIdDocteur() {
        return idDocteur;
    }
    public void setIdDocteur(Integer idDocteur) {
        this.idDocteur = idDocteur;
    }

    public String getNomDocteur() {
        return nomDocteur;
    }
    public void setNomDocteur(String nomDocteur) {
        this.nomDocteur = nomDocteur;
    }

    public Integer getIdEmplacement() {
        return idEmplacement;
    }
    public void setIdEmplacement(Integer idEmplacement) {
        this.idEmplacement = idEmplacement;
    }

    public String getEmplacement() {
        return emplacement;
    }
    public void setEmplacement(String emplacement) {
        this.emplacement = emplacement;
    }

    public BigDecimal getTemperature() {
        return temperature;
    }
    public void setTemperature(BigDecimal temperature) {
        this.temperature = temperature;
    }

    public BigDecimal getPoids() {
        return poids;
    }
    public void setPoids(BigDecimal poids) {
        this.poids = poids;
    }

    public Integer getPulsation() {
        return pulsation;
    }
    public void setPulsation(Integer pulsation) {
        this.pulsation = pulsation;
    }

    public Integer getTensionSystolique() {
        return tensionSystolique;
    }
    public void setTensionSystolique(Integer tensionSystolique) {
        this.tensionSystolique = tensionSystolique;
    }

    public Integer getTensionDiastolique() {
        return tensionDiastolique;
    }
    public void setTensionDiastolique(Integer tensionDiastolique) {
        this.tensionDiastolique = tensionDiastolique;
    }

    public List<OrdonnanceMedicamentDTO> getMedicaments() {
        return medicaments;
    }
    public void setMedicaments(List<OrdonnanceMedicamentDTO> medicaments) {
        this.medicaments = medicaments;
    }
}
