(require '[clojure.string :as str])
(require '[clojure.java.io :as io])

(def here (.getParentFile (io/file *file*)))

(def input (slurp (io/file here "input.txt")))

(defn line-to-edges [line]
  (let [[src dsts]
        (str/split line #"-")] [src (str/split dsts #",")]))

(def raw-graph
  (->> input (str/split-lines) (map line-to-edges)))

(def directed-graph
  (for [[head tails] raw-graph tail tails] [head tail]))

(def undirected-graph-raw (concat directed-graph (map (fn [[a b]] [b a]) directed-graph)))

(def undirected-graph (apply merge-with into (map (fn [[a b]] {a #{b}}) undirected-graph-raw)))

(def initial-ranks
  (update-vals
   undirected-graph
   (fn [dsts] {:dsts dsts :rank (if (= (count dsts) 2) 0 nil)})))

(defn keys-of-i [graph i]
  (for [[k v] graph :when (= (:rank v) i)] k))

(defn propagated [ranks i]
  (let [koi (keys-of-i ranks i)]
    (update-vals ranks (fn [v]
                         (if (and
                              (nil? (:rank v))
                              (some (:dsts v) koi))
                           (assoc v :rank (inc i)) v)))))

(def fully-ranked (reduce propagated initial-ranks (range (count undirected-graph))))

(def just-ranks (update-vals fully-ranked (fn [v] (:rank v))))

(print "Part 1: " (key (apply max-key val just-ranks)))
