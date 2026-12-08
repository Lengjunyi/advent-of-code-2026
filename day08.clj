(defn letter [seed position]
  (loop [p position]
    (if (< p (count seed))
      (nth seed (int p))
      (let [q (- p (count seed))
            n (quot (inc (.sqrt (biginteger (inc (*' 8 q))))) 2)
            offset (- q (quot (*' n (dec n)) 2))]
        (recur (- (*' 2 n) 2 offset))))))

(let [input (slurp *in*)
      [_ seed] (re-find #"Seed:\s*([a-z]+)" input)
      [start length] (map bigint (re-seq #"\d+" input))]
  (doseq [offset [0 100000000000000N]]
    (println (apply str (map #(letter seed %)
                            (range (+ (dec start) offset)
                                   (+ (dec start) offset length)))))))
