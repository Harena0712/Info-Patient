package patient.session;

import java.util.HashMap;
import java.util.Map;

public class Session {

    private Map<String, Object> attributs = new HashMap<>();

    public void add(String cle, Object valeur) { 
        attributs.put(cle, valeur); 
    }
    public Object get(String cle) { 
        return attributs.get(cle); 
    }
    public void remove(String cle) { 
        attributs.remove(cle); 
    }
    public boolean contains(String cle) { 
        return attributs.containsKey(cle); 
    }
    public Map<String, Object> getAttributs() { 
        return attributs; 
    }
    public void setAttributs(Map<String, Object> attributs) { 
        this.attributs = attributs; 
    }
}