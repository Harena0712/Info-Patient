package patient.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "ordonnance_medicament")
public class OrdonnanceMedicament {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_ordonnance", nullable = false)
    private Ordonnance ordonnance;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_medicament", nullable = false)
    private Medicament medicament;

    @Column(name = "dose_matin", nullable = false)
    private Integer doseMatin = 0;

    @Column(name = "dose_midi", nullable = false)
    private Integer doseMidi = 0;

    @Column(name = "dose_soir", nullable = false)
    private Integer doseSoir = 0;

    @Column(name = "duree_jours", nullable = false)
    private Integer dureeJours;

    public OrdonnanceMedicament() {}

    public OrdonnanceMedicament(Ordonnance ordonnance, Medicament medicament, Integer doseMatin,
            Integer doseMidi, Integer doseSoir, Integer dureeJours) {
        this.ordonnance = ordonnance;
        this.medicament = medicament;
        this.doseMatin = doseMatin;
        this.doseMidi = doseMidi;
        this.doseSoir = doseSoir;
        this.dureeJours = dureeJours;
    }

    public Integer getId() {
        return id;
    }
    public void setId(Integer id) {
        this.id = id;
    }

    public Ordonnance getOrdonnance() {
        return ordonnance;
    }
    public void setOrdonnance(Ordonnance ordonnance) {
        this.ordonnance = ordonnance;
    }

    public Medicament getMedicament() {
        return medicament;
    }
    public void setMedicament(Medicament medicament) {
        this.medicament = medicament;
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
