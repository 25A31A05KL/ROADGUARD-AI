package com.roadguard;
import org.springframework.web.bind.annotation.*; import java.util.*; import java.util.concurrent.CopyOnWriteArrayList;
@RestController @RequestMapping("/api/reports") public class ReportController {
 private final List<Map<String,Object>> reports=new CopyOnWriteArrayList<>();
 @GetMapping public List<Map<String,Object>> all(){return reports;}
 @PostMapping public Map<String,Object> create(@RequestBody Map<String,Object> body){body.put("id",reports.size()+1);body.putIfAbsent("status","PENDING");reports.add(new HashMap<>(body));return body;}
 @PatchMapping("/{id}/status") public Map<String,Object> update(@PathVariable int id,@RequestBody Map<String,String> body){return reports.stream().filter(r->Objects.equals(r.get("id"),id)).findFirst().map(r->{r.put("status",body.getOrDefault("status","REVIEWED"));return r;}).orElse(Map.of("error","Not found"));}
}
