package patient.entity;

import java.math.BigDecimal;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "ordonnance")
public class Ordonnance {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_consultation", nullable = false, unique = true)
    private Consultation consultation;

    @Column(name = "temperature", nullable = false, precision = 4, scale = 1)
    private BigDecimal temperature;

    @Column(name = "poids", nullable = false, precision = 5, scale = 2)
    private BigDecimal poids;

    @Column(name = "pulsation", nullable = false)
    private Integer pulsation;

    @Column(name = "tension_systolique", nullable = false)
    private Integer tensionSystolique;

    @Column(name = "tension_diastolique", nullable = false)
    private Integer tensionDiastolique;

    public Ordonnance() {}

    public Ordonnance(Consultation consultation, BigDecimal temperature, BigDecimal poids,
            Integer pulsation, Integer tensionSystolique, Integer tensionDiastolique) {
        this.consultation = consultation;
        this.temperature = temperature;
        this.poids = poids;
        this.pulsation = pulsation;
        this.tensionSystolique = tensionSystolique;
        this.tensionDiastolique = tensionDiastolique;
    }

    public Integer getId() {
        return id;
    }
    public void setId(Integer id) {
        this.id = id;
    }

    public Consultation getConsultation() {
        return consultation;
    }
    public void setConsultation(Consultation consultation) {
        this.consultation = consultation;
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
}
